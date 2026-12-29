<!-- TEMPLATE: public README for humans (English). Target: /README.md. Fill placeholders. Markers: (if a logo); (if it runs services); (if it is run by its users: CLI, library, app); (if deployed); (M+). Delete lines and sections whose marker does not apply, then delete the markers and this comment. See handbook/13-writing-and-presentation.md. -->
(if a logo) <p align="center"><img src="{{LOGO_PATH}}" alt="{{PROJECT_NAME}}" width="160" /></p>

<h1 align="center">{{PROJECT_NAME}}</h1>

<h4 align="center">{{ONE_LINE_PITCH}}, built with <a href="{{TECH_1_URL}}">{{TECH_1}}</a> and <a href="{{TECH_2_URL}}">{{TECH_2}}</a>.</h4>

<p align="center">
  <a href="#about">About</a> •
  <a href="#setup">Setup</a> •
  <a href="#usage">Usage</a> •
  <a href="#production">Production</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#tools">Tools</a> •
  <a href="#author">Author</a>
</p>

## About

- **{{KEY_FEATURE_1}}**: {{DETAIL_1}}.
- **{{KEY_FEATURE_2}}**: {{DETAIL_2}}.
- **{{KEY_FEATURE_3}}**: {{DETAIL_3}}.

## Setup

Requirements: {{REQUIREMENTS}}.

```bash
{{SETUP_COMMANDS}}
```

Run `{{TEST_CMD}}` to run the tests, and `{{HELP_CMD}}` to list all commands.

(if it runs services)

| Service | URL |
|---|---|
| {{SERVICE}} | {{URL}} |

## Usage

(if it is run by its users: CLI, library, app)

```bash
{{USAGE_EXAMPLE}}
```

## Production

(if deployed) {{PRODUCTION_STEPS}}

## Architecture

```
{{TREE}}
```

- {{ARCH_RULE_1}}
- {{ARCH_RULE_2}}

Full details in `docs/ARCH.md`.

## Tools

##### Core ones.

- [{{TOOL}}]({{TOOL_URL}}) ({{TOOL_ROLE}})

##### Data.

- [{{TOOL}}]({{TOOL_URL}}) ({{TOOL_ROLE}})

##### Testing.

- [{{TOOL}}]({{TOOL_URL}}) ({{TOOL_ROLE}})

##### Code formatter, and other environment development tools.

- [{{TOOL}}]({{TOOL_URL}}) ({{TOOL_ROLE}})
- (M+) [Claude Code](https://claude.com/claude-code) (parallel review agents and project skills)

## Author

**made by {{AUTHOR_HANDLE}} | {{AUTHOR_NAME}}**

Distributed under the **{{LICENSE_NAME}}** license. See `LICENSE` for more information.

**ANY TIPS OR FEEDBACK IS HIGHLY APPRECIATED! 🐸**

---
