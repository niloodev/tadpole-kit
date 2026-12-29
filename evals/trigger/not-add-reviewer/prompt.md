---
description: Adding one piece to a project that already has its harness must not load the bootstrap skill.
tags: [trigger]
runs: 3
max_turns: 8
timeout_seconds: 300
allowed_tools: [Read, Glob, Grep, Skill]
---
This project already has AGENTS.md, reviewers and skills set up. Add one more reviewer agent to it, focused on SQL migrations.
