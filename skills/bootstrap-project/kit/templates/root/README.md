<!-- TEMPLATE: public README for humans (English). Target: /README.md. Fill placeholders. Delete the lines whose marker does not apply (on a heading, the whole section), then the markers; when a section goes, its link in the navigation goes too. The subtitle names one or two main technologies: with one, cut from " and" to the closing "</a>". Author: keep one of the two author lines, the one with the handle when it is known. Without an author and a license, delete the Author section and its nav link. At bootstrap little runs yet: USAGE_EXAMPLE says what is planned. An install or publish command that does not exist yet: write the command the project will have and say it is not published yet. Production is one or two lines on how it reaches its users (hosting, a registry, release binaries); the rest lives in docs/DEPLOY.md. Delete this comment. See handbook/13-writing-and-presentation.md. -->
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

(if installed by its users) Install it with `{{USER_INSTALL_CMD}}`. To work on the code instead:

```bash
{{SETUP_COMMANDS}}
```

Run `{{TEST_CMD}}` to run the tests.
(if the entry point has a help command) Run `{{HELP_CMD}}` to list all commands.

### Services

(if services)

| Service | URL |
|---|---|
| {{SERVICE}} | {{URL}} |

## Usage

(if its users run it themselves: CLI, library, script)

```bash
{{USAGE_EXAMPLE}}
```

## Production

(if deployed)

{{PRODUCTION_STEPS}}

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

(if it stores data)

- [{{TOOL}}]({{TOOL_URL}}) ({{TOOL_ROLE}})

##### Testing.

- [{{TOOL}}]({{TOOL_URL}}) ({{TOOL_ROLE}})

##### Code formatter, and other environment development tools.

- [{{TOOL}}]({{TOOL_URL}}) ({{TOOL_ROLE}})
- (M+) [Claude Code](https://claude.com/claude-code) (parallel review agents and project skills)

## Author

**made by {{AUTHOR_NAME}}**

(if the author handle is known) **made by {{AUTHOR_HANDLE}} | {{AUTHOR_NAME}}**

(if a license) Distributed under the **{{LICENSE_NAME}}** license. See `LICENSE` for more information.

---
