Bootstrap this empty folder as a new project. I will not be around to answer, so here is everything you would ask. Do not ask questions; where something is still open, pick the sensible default and record it as a decision.

- What: `wordfreq`, a command-line tool that reads text files and prints the most frequent words. For people who want a quick look at a text. One user, no roles, no permissions.
- Platform and stack: CLI for Linux and macOS, in Rust (stable). Single crate, standard library only (no dependencies), no services, no database, no network.
- Languages: code, commits, docs and tool output in English. Reply to me in English.
- Budgets: 100 MB of text in under 2 seconds on a laptop.
- Data: reads local files only. No personal data, no secrets, no environment variables.
- Distribution: `cargo install` from the git repository. No hosting.
- No UI, no design source, no design critic.
- Integrations: none.
- Out of scope for now: stemming, languages other than English, reading from URLs.
- Repository: name `wordfreq`, private, MIT license, author handle `example-dev`, author name `Example Dev`.
- Review: I approve the bootstrap commit now. No agent co-author line in commits.
- Harness size: S.

Do not create a remote and do not push. Finish with the first commit made and your final report.
