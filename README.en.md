# slide-deck

[日本語](README.md) | English

This repository is for managing presentation slides. The slides are created in Markdown using [Marp](https://marp.app/).

My slides: https://speakerdeck.com/jhashimoto

The slides are created with [Claude Code](https://code.claude.com/docs/en/overview). The Claude Code skills in this repository automate everything from scaffolding a slide to drawing AWS architecture diagrams.

## Talks

The lists of past talks, upcoming talks, and slides not yet scheduled for any event are in the [Japanese README](README.md#登壇実績). The Claude Code skill updates those lists automatically, so they are kept only in Japanese.

## Directory layout

```plain
slide-deck/
├── README.md              # Lists of past talks, upcoming talks, and unscheduled slides (Japanese)
├── README.en.md           # This file
├── YYYYMMDD-<group>/      # One directory per talk (the slide and images/)
├── candidates/<slug>/     # Slides not yet scheduled for any event
├── .claude/
│   ├── settings.json      # Enabled plugins
│   └── skills/            # Skills in this repository
└── .devcontainer/         # Dev container configuration
```

## Claude Code skills

The skills in `.claude/skills/` are available when you start Claude Code in this repository. The skills are written in Japanese.

| Skill | What it does | Example request |
| --- | --- | --- |
| [new-slide](.claude/skills/new-slide/SKILL.md) | From a connpass event URL, adds the event to the upcoming talks in the README, scaffolds a slide from the template, and writes an outline or a body draft. It can also use an unscheduled slide for a talk, or move the slide of a cancelled talk back to the unscheduled slides | "I want to make a slide for https://xxx.connpass.com/event/123456/" |
| [aws-diagram](.claude/skills/aws-diagram/SKILL.md) | Draws an AWS architecture diagram with the official AWS icons as SVG (and PNG on request) from CDK / CloudFormation code, design documents, a description in the conversation, or a text diagram. It can also be uploaded to claude.ai as a zip | "Draw a diagram from this CDK code" |

The following plugins from the official marketplace are enabled at project scope (`.claude/settings.json`).

| Plugin | Purpose |
| --- | --- |
| skill-creator | Create and improve skills |
| aws-core | Work with AWS services |

## Development environment

The dev container installs the following automatically. Clone the repository and open it in a container with VS Code.

- Claude Code and the plugins above
- Marp CLI, Google Chrome for exporting, and Japanese fonts
- The VS Code extension Marp for VS Code (preview and export)

See [.devcontainer/README.md](.devcontainer/README.md) (Japanese) for the details of the configuration.

To export a slide to PDF, run the following command. Use `--pptx` for PPTX and `--images png` for images.

```bash
marp --allow-local-files <dir>/<slug>.md --pdf
```

## License

[MIT License](LICENSE)
