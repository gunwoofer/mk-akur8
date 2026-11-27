import { NextResponse } from "next/server";
import { getServerSupabase } from "@/lib/supabase-server";

interface WinStatsRow {
  player_id: string;
  current_streak: number;
  best_streak: number;
  best_streak_at: string | null;
}

// Streaks are computed by the player_win_stats view: a solo GP win extends a player's
// streak, any other GP they play breaks it, GPs they skip don't count.
export async function GET() {
  const supabase = getServerSupabase();
  const [{ data, error }, { data: playerRows, error: playerError }] = await Promise.all([
    supabase.from("player_win_stats").select("player_id, current_streak, best_streak, best_streak_at"),
    supabase.from("players").select("id, name"),
  ]);
  if (error || playerError) {
    return NextResponse.json({ error: (error ?? playerError)!.message }, { status: 500 });
  }

  const rows = (data ?? []) as WinStatsRow[];
  if (rows.length === 0) return NextResponse.json(null);

  const streaks: Record<string, number> = {};
  for (const r of rows) if (r.current_streak >= 1) streaks[r.player_id] = r.current_streak;

  // The record belongs to whoever reached it first.
  const best = rows
    .filter((r) => r.best_streak > 0 && r.best_streak_at)
    .sort((a, b) => b.best_streak - a.best_streak || Date.parse(a.best_streak_at!) - Date.parse(b.best_streak_at!))[0];
  const names = new Map((playerRows ?? []).map((p: { id: string; name: string }) => [p.id, p.name]));

  return NextResponse.json({
    streaks,
    best_ever: best
      ? { player_id: best.player_id, player_name: names.get(best.player_id) ?? "Unknown", streak: best.best_streak }
      : null,
  });
}
