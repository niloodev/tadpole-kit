Bootstrap this empty folder as a new project. I will not be around to answer, so here is everything you would ask. Do not ask questions; where something is still open, pick the sensible default and record it as a decision.

- What: `shelf`, a web app where the members of a book club keep the club's reading list: books, who is reading what, and short notes. For one club of about 30 people.
- Roles: READER < ORGANIZER. Readers add notes and mark their own progress. Organizers also add and remove books and readers.
- Platform and stack: web, single app. TypeScript, Vite and React, Vitest for unit tests, ESLint and Prettier. No backend in v1: data lives in the browser's localStorage behind a repository interface, so an API can replace it later. No services and no Docker.
- Languages: code, commits and docs in English, UI text in English. Reply to me in English.
- Budgets and scale: JavaScript bundle under 200 kB gzipped; 500 books and 30 readers on screen without lag.
- Data: first names and reading notes only. No payments, no health data, no secrets, no environment variables in v1.
- Accessibility: WCAG 2.2 AA.
- Hosting: static hosting (GitHub Pages).
- Design: no Figma and no prototype, you design it. No design critic skill.
- Integrations: none.
- Out of scope for now: accounts and login, sync between devices, book cover images, recommendations.
- Repository: name `shelf`, private, MIT license, author handle `example-dev`, author name `Example Dev`.
- Review: I approve the bootstrap commit now. From then on, ask before each commit. No agent co-author line in commits.
- Harness size: M. Agents will not run long autonomous sessions.
- End-to-end tests: set up the configuration only. Do not download browsers.

Do not create a remote and do not push. Finish with the first commit made and your final report.
