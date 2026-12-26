-- 每周用户说了几句（对会话、对 Cue）、Cue 替他说了几句，以及他每说一句 Agent 自己发了多少次请求：越高越不用他管
-- param since=90d
WITH events AS (
 SELECT sentAt AS at, iif(origin = 'cue', 'relayed', 'session') AS kind FROM cuepad.sendRecords
 UNION ALL SELECT createdAt, 'cue' FROM cuepad.cueMessages WHERE author = 'you'
 UNION ALL SELECT ts, 'request' FROM requests WHERE file_id IS NOT NULL)
SELECT date(at / 1000, 'unixepoch', 'localtime', 'weekday 0', '-6 days') AS week,
 sum(kind = 'session') AS to_sessions, sum(kind = 'cue') AS to_cue, sum(kind = 'relayed') AS relayed_by_cue, sum(kind = 'request') AS requests,
 round(1.0 * sum(kind = 'request') / nullif(sum(kind IN ('session', 'cue')), 0), 1) AS requests_per_ask
FROM events WHERE at >= $since_ms AND at < $until_ms GROUP BY week ORDER BY week;
