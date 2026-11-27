-- P1 counts and win streaks computed in Postgres: the API used to download every
-- race result on each dashboard refresh to count them (most of the egress that paused
-- the free plan in Nov 2026). This returns one small row per player instead.
--
-- Streak: consecutive GPs won alone (best human position, not shared). GPs a player
-- skipped don't break it. best_streak_at = when the best run reached its length, so
-- the earliest player to reach the record keeps it.
create view player_win_stats with (security_invoker = true) as
with gp as (
  select rr.player_id, rr.match_id, rr.position, m.played_at,
         rr.position = min(rr.position) over (partition by rr.match_id)
           and count(*) over (partition by rr.match_id, rr.position) = 1 as solo_win
    from race_results rr
    join matches m on m.id = rr.match_id
),
runs as (
  select *, count(*) filter (where not solo_win)
              over (partition by player_id order by played_at, match_id) as run
    from gp
),
run_lengths as (
  select player_id, run, count(*) as length, max(played_at) as reached_at
    from runs where solo_win
   group by player_id, run
),
last_run as (
  select player_id, max(run) as run from runs group by player_id
)
select l.player_id,
       (select count(*) from gp where gp.player_id = l.player_id and gp.position = 1)::int as p1_count,
       coalesce((select length from run_lengths r where r.player_id = l.player_id and r.run = l.run), 0)::int as current_streak,
       coalesce(b.length, 0)::int as best_streak,
       b.reached_at as best_streak_at
  from last_run l
  left join lateral (
    select length, reached_at from run_lengths r
     where r.player_id = l.player_id
     order by length desc, reached_at asc limit 1
  ) b on true;
