CREATE TABLE IF NOT EXISTS feedback (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  source      TEXT,
  content     TEXT,
  sentiment   REAL,
  theme       TEXT,
  urgency     TEXT,
  status      TEXT DEFAULT 'open',
  created_at  TEXT DEFAULT (datetime('now'))
);

INSERT INTO feedback (source, content, sentiment, theme, urgency, status, created_at) VALUES
('github',   'OAuth login is completely broken after yesterday''s deploy. Users are getting 401 errors on every attempt.',                                                           8.0,  'auth',        'high',   'open',        '2026-04-28 14:23:00'),
('discord',  'The rate limiting on the API is way too aggressive. We''re hitting limits on basic operations that should never be throttled.',                                       22.0, 'api',         'high',   'open',        '2026-04-28 10:15:00'),
('support',  'The getting started guide still references the old v1 API endpoints. Very confusing for new developers onboarding.',                                                  35.0, 'docs',        'medium', 'in-progress', '2026-04-27 16:45:00'),
('twitter',  'Just discovered the new dark mode — this is exactly what I needed! The dashboard looks so much better now.',                                                         95.0, 'ui',          'low',    'resolved',    '2026-04-27 09:30:00'),
('github',   'The 2FA setup flow is really confusing. The QR code step doesn''t explain which app to use and first-time users get completely lost.',                               38.0, 'auth',        'medium', 'open',        '2026-04-26 11:20:00'),
('discord',  'API response times are consistently under 50ms now. Whatever you did in the last release really improved performance across the board.',                             96.0, 'api',         'low',    'resolved',    '2026-04-26 08:00:00'),
('support',  'Password reset emails are not arriving. Checked spam folder, nothing there. Multiple users on our team are affected, blocking access.',                               5.0, 'auth',        'high',   'open',        '2026-04-25 17:30:00'),
('twitter',  'Mobile layout completely breaks on iPhone SE. The sidebar overlaps the main content and nothing is clickable on that screen size.',                                  12.0, 'ui',          'medium', 'in-progress', '2026-04-25 13:10:00'),
('github',   'There are zero code examples for webhooks in the documentation. Had to reverse-engineer the payload format from source code.',                                       30.0, 'docs',        'medium', 'open',        '2026-04-24 15:55:00'),
('discord',  'GraphQL endpoint is returning 500 errors intermittently. Happens about 1 in 10 requests when under high load conditions.',                                           10.0, 'api',         'high',   'open',        '2026-04-24 12:40:00'),
('support',  'Dashboard takes 8+ seconds to load when you have more than 500 records. It is basically unusable for teams with large datasets.',                                    15.0, 'ui',          'high',   'in-progress', '2026-04-23 16:20:00'),
('twitter',  'SSO integration with Okta works perfectly now. Completely seamless single sign-on experience for our whole company.',                                                92.0, 'auth',        'low',    'resolved',    '2026-04-23 10:05:00'),
('github',   'The pagination documentation is unclear about cursor-based vs offset pagination. No working examples are provided for either approach.',                             40.0, 'docs',        'low',    'open',        '2026-04-22 14:30:00'),
('discord',  'Would really love a bulk CSV export feature. Having to download records one by one is extremely tedious when managing large datasets.',                              55.0, 'ui',          'medium', 'open',        '2026-04-22 09:15:00'),
('support',  'The API changelog is buried deep inside the docs tree. I missed a breaking change last week because I simply could not find the page.',                              28.0, 'docs',        'low',    'resolved',    '2026-04-21 11:45:00'),
('twitter',  'Just shipped my first integration using your API. The developer experience is fantastic — clear docs, a sandbox that actually works, great SDKs.',                  97.0, 'api',         'low',    'resolved',    '2026-04-21 08:20:00'),
('github',   'Access tokens expire after 1 hour with no silent refresh option. Sessions keep dropping in the middle of active work, which is very disruptive.',                   18.0, 'auth',        'high',   'open',        '2026-04-20 15:00:00'),
('discord',  'The Python SDK is completely missing examples for async usage. The sync examples provided do not translate well to modern async/await codebases.',                   32.0, 'docs',        'medium', 'in-progress', '2026-04-20 11:30:00'),
('support',  'There are serious color contrast issues throughout the settings panel. Text is nearly unreadable for users with low vision or in bright environments.',              20.0, 'ui',          'medium', 'open',        '2026-04-19 14:15:00'),
('twitter',  'Webhook delivery is completely unreliable right now. We are missing roughly 20% of events in production. This is a critical blocker for our integration.',           3.0, 'api',         'high',   'open',        '2026-04-19 09:45:00');
