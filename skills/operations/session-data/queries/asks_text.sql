-- 用户说过的原话，一行一句：复盘时逐条读它再归类
-- param since=14d
WITH said AS (
 SELECT r.sentAt AS at, coalesce(p.name, '') AS project, coalesce(nullif(r.targetName, ''), s.title, '') AS session, r.content AS text
 FROM cuepad.sendRecords r LEFT JOIN cuepad.piSessionStates s ON s.sessionID = r.targetRef LEFT JOIN cuepad.projects p ON p.id = s.projectID
 WHERE r.origin IS NOT 'cue'
 UNION ALL SELECT createdAt, 'Cue', '', text FROM cuepad.cueMessages WHERE author = 'you')
SELECT strftime('%m-%d %H:%M', at / 1000, 'unixepoch', 'localtime') AS at_local, project, session, substr(replace(text, char(10), ' '), 1, 400) AS text
FROM said WHERE at >= $since_ms AND at < $until_ms ORDER BY at;
