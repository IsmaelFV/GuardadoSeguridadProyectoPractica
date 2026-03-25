/**
 * AI Service — server-side OpenAI integration for TaskFlowIA.
 *
 * All calls happen on the server (Astro SSR routes). The API key
 * is never exposed to the browser.
 */
import type { Task, Project } from '../supabase/types';

// ── Types ────────────────────────────────────────────────────

export interface AiEstimateResult {
  estimate_minutes: number;
  reasoning: string;
}

export interface AiSubtask {
  title: string;
  estimate_minutes: number | null;
  priority: 'low' | 'medium' | 'high' | 'urgent';
}

export interface AiSubtasksResult {
  subtasks: AiSubtask[];
  reasoning: string;
}

export interface AiSummaryResult {
  summary: string;
  highlights: string[];
  risks: string[];
}

// ── Helpers ──────────────────────────────────────────────────

function getApiKey(): string {
  const key = import.meta.env.OPENAI_API_KEY;
  if (!key) throw new Error('OPENAI_API_KEY no configurada');
  return key;
}

const MODEL = 'gpt-4o-mini';
const MAX_TOKENS = 1024;

interface ChatMessage {
  role: 'system' | 'user';
  content: string;
}

async function chatCompletion(messages: ChatMessage[]): Promise<string> {
  const apiKey = getApiKey();

  const res = await fetch('https://api.openai.com/v1/chat/completions', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${apiKey}`,
    },
    body: JSON.stringify({
      model: MODEL,
      messages,
      max_tokens: MAX_TOKENS,
      temperature: 0.3,
      response_format: { type: 'json_object' },
    }),
  });

  if (!res.ok) {
    const err = await res.text();
    throw new Error(`OpenAI API error (${res.status}): ${err}`);
  }

  const data = await res.json();
  const content = data?.choices?.[0]?.message?.content;
  if (typeof content !== 'string') {
    throw new Error('Respuesta vacía de OpenAI');
  }
  return content;
}

// ── Public functions ─────────────────────────────────────────

/**
 * Estimate the time (in minutes) a task would take based on its
 * title, priority, status, and project context.
 */
export async function estimateTask(
  task: Task,
  projectName: string,
): Promise<AiEstimateResult> {
  const messages: ChatMessage[] = [
    {
      role: 'system',
      content: [
        'Eres un asistente de gestión de proyectos de software.',
        'Estima cuántos minutos tomará completar la tarea descrita.',
        'Responde SOLO en JSON con el formato: { "estimate_minutes": number, "reasoning": "string" }.',
        'El razonamiento debe ser conciso (1-2 oraciones en español).',
      ].join(' '),
    },
    {
      role: 'user',
      content: [
        `Proyecto: ${projectName}`,
        `Tarea: ${task.title}`,
        `Prioridad: ${task.priority}`,
        `Estado: ${task.status}`,
        task.estimate_minutes ? `Estimación actual: ${task.estimate_minutes} min` : '',
      ].filter(Boolean).join('\n'),
    },
  ];

  const raw = await chatCompletion(messages);
  const parsed = JSON.parse(raw);

  const minutes = Number(parsed.estimate_minutes);
  if (!Number.isFinite(minutes) || minutes <= 0) {
    throw new Error('La IA devolvió una estimación inválida');
  }

  return {
    estimate_minutes: Math.round(minutes),
    reasoning: String(parsed.reasoning ?? ''),
  };
}

/**
 * Generate subtask suggestions for a parent task.
 */
export async function generateSubtasks(
  task: Task,
  projectName: string,
  existingSubtasks: string[] = [],
): Promise<AiSubtasksResult> {
  const messages: ChatMessage[] = [
    {
      role: 'system',
      content: [
        'Eres un asistente de gestión de proyectos de software.',
        'Descompón la tarea principal en subtareas accionables.',
        'Genera entre 3 y 7 subtareas.',
        'Responde SOLO en JSON con el formato:',
        '{ "subtasks": [{ "title": "string", "estimate_minutes": number|null, "priority": "low"|"medium"|"high"|"urgent" }], "reasoning": "string" }.',
        'El razonamiento debe ser conciso (1-2 oraciones en español).',
      ].join(' '),
    },
    {
      role: 'user',
      content: [
        `Proyecto: ${projectName}`,
        `Tarea principal: ${task.title}`,
        `Prioridad: ${task.priority}`,
        `Estado: ${task.status}`,
        existingSubtasks.length > 0
          ? `Subtareas existentes (no repetir): ${existingSubtasks.join(', ')}`
          : '',
      ].filter(Boolean).join('\n'),
    },
  ];

  const raw = await chatCompletion(messages);
  const parsed = JSON.parse(raw);

  if (!Array.isArray(parsed.subtasks) || parsed.subtasks.length === 0) {
    throw new Error('La IA no generó subtareas válidas');
  }

  const validPriorities = ['low', 'medium', 'high', 'urgent'];
  const subtasks: AiSubtask[] = parsed.subtasks.map((s: Record<string, unknown>) => ({
    title: String(s.title ?? ''),
    estimate_minutes: typeof s.estimate_minutes === 'number' && s.estimate_minutes > 0
      ? Math.round(s.estimate_minutes)
      : null,
    priority: validPriorities.includes(String(s.priority)) ? String(s.priority) as AiSubtask['priority'] : 'medium',
  }));

  return {
    subtasks,
    reasoning: String(parsed.reasoning ?? ''),
  };
}

/**
 * Generate a project summary based on its tasks and metadata.
 */
export async function summarizeProject(
  project: Project,
  tasks: { title: string; status: string; priority: string }[],
  memberCount: number,
): Promise<AiSummaryResult> {
  const statusCounts: Record<string, number> = {};
  for (const t of tasks) {
    statusCounts[t.status] = (statusCounts[t.status] ?? 0) + 1;
  }

  const messages: ChatMessage[] = [
    {
      role: 'system',
      content: [
        'Eres un asistente de gestión de proyectos de software.',
        'Resume el estado del proyecto para el equipo directivo.',
        'Responde SOLO en JSON con el formato:',
        '{ "summary": "string (2-3 oraciones)", "highlights": ["string", ...], "risks": ["string", ...] }.',
        'Incluye max 5 highlights y max 5 risks. Todo en español.',
      ].join(' '),
    },
    {
      role: 'user',
      content: [
        `Proyecto: ${project.name}`,
        project.client_name ? `Cliente: ${project.client_name}` : '',
        `Estado: ${project.status}`,
        `Inicio: ${project.start_date ?? 'No definido'}`,
        `Fin estimado: ${project.end_date_est ?? 'No definido'}`,
        project.budget_hours != null ? `Presupuesto: ${project.budget_hours}h` : '',
        `Miembros: ${memberCount}`,
        `Total tareas: ${tasks.length}`,
        `Distribución: ${Object.entries(statusCounts).map(([k, v]) => `${k}=${v}`).join(', ')}`,
        tasks.length > 0
          ? `Tareas de alta prioridad: ${tasks.filter((t) => t.priority === 'high' || t.priority === 'urgent').map((t) => t.title).slice(0, 10).join(', ') || 'ninguna'}`
          : '',
      ].filter(Boolean).join('\n'),
    },
  ];

  const raw = await chatCompletion(messages);
  const parsed = JSON.parse(raw);

  return {
    summary: String(parsed.summary ?? ''),
    highlights: Array.isArray(parsed.highlights) ? parsed.highlights.map(String).slice(0, 5) : [],
    risks: Array.isArray(parsed.risks) ? parsed.risks.map(String).slice(0, 5) : [],
  };
}
