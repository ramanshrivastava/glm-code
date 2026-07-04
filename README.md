<div align="center">

<p>
  <img alt="Claude" height="52" src="https://unpkg.com/@lobehub/icons-static-png@1.91.0/light/claude-color.png">
  &nbsp;&nbsp;<b>+</b>&nbsp;&nbsp;
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://unpkg.com/@lobehub/icons-static-png@1.91.0/dark/zai.png">
    <img alt="Z.ai" height="44" src="https://unpkg.com/@lobehub/icons-static-png@1.91.0/light/zai.png">
  </picture>
</p>

# ⚡ glm-code

### Run Claude Code on Z.ai's GLM models with one little command: `glm`

**A world-class harness + a frontier-level model, for a fraction of the price.** 🧠💸

*Keep the Claude Code you love. Swap the brain behind it.* 😉

`claude` → still Anthropic.  `glm` → GLM-5.2.  Same keys, same UI, zero conflict. 🔄

</div>

---

## 🤔 What is this?

[Claude Code](https://claude.com/claude-code) is a joy to use — but it's wired to Anthropic's
models. Turns out [Z.ai](https://z.ai)'s **GLM** models speak the same Anthropic API dialect,
so with a handful of environment variables you can point the *exact same* Claude Code at GLM
and draw on your **Z.ai Coding Plan** quota instead.

This repo bottles that trick into a single command:

```console
$ glm
```

…which launches Claude Code, but running on GLM-5.2. Your normal `claude` command stays 100%
Anthropic. Run them **side by side in two terminals** — they never step on each other. 🪄

## ✨ How it works

`glm` is just a tiny shell function. When you call it, it sets a few env vars **for that one
process only** and hands off to `claude`:

| What | Value | Why |
|---|---|---|
| 🌐 `ANTHROPIC_BASE_URL` | `https://api.z.ai/api/anthropic` | Z.ai's Anthropic-compatible endpoint |
| 🔑 `ANTHROPIC_AUTH_TOKEN` | *your Z.ai key* | Read from `~/.zai_key`, never hardcoded |
| 🧠 `ANTHROPIC_DEFAULT_OPUS_MODEL` | `glm-5.2` | Map the "opus" tier → GLM |
| 🧠 `ANTHROPIC_DEFAULT_SONNET_MODEL` | `glm-5.2` | Map the "sonnet" tier → GLM |
| 🍃 `ANTHROPIC_DEFAULT_HAIKU_MODEL` | `glm-4.7` | Map the "haiku" tier → GLM |
| 📁 `CLAUDE_CONFIG_DIR` | `~/.claude-glm` | Separate config dir so GLM & real Claude never collide |

Because the env is per-process, plain `claude` is completely untouched. 💯

## 📦 Prerequisites

- **Claude Code**, already installed → check with `claude --version`
  ([install guide](https://docs.claude.com/en/docs/claude-code/setup))
- **A Z.ai Coding Plan API key** → grab one at [z.ai](https://z.ai)

## 🚀 Install

```console
$ git clone https://github.com/ramanshrivastava/glm-code.git
$ cd glm-code
$ ./install.sh
```

The installer will:

1. 📄 Copy the `glm` function to `~/.config/glm-code/glm.sh`
2. 🔗 Wire it into your `~/.zshrc` and/or `~/.bashrc` (idempotent — re-run anytime)
3. 🔐 Ask for your Z.ai key (hidden input) and save it to `~/.zai_key` with `chmod 600`

Then reload your shell and go:

```console
$ exec "$SHELL"   # or just open a new terminal
$ glm
```

> 💡 **Prefer non-interactive?** `./install.sh --key YOUR_ZAI_KEY` (or `ZAI_KEY=… ./install.sh`).

## 🎮 Usage

```console
$ glm                       # launch Claude Code on GLM, interactive
$ glm "refactor this file"  # every argument is forwarded straight to claude
$ glm --version             # yep, all the normal claude flags work too
```

Anything you'd type after `claude`, type after `glm`. That's the whole API. 😄

## 🔧 Configuration

Everything's overridable with env vars — no editing files required:

| Variable | Default | What it does |
|---|---|---|
| `ZAI_KEY_FILE` | `~/.zai_key` | Where your key lives |
| `GLM_CONFIG_DIR` | `~/.claude-glm` | Isolated Claude config dir for GLM sessions |
| `GLM_OPUS_MODEL` | `glm-5.2` | Model for the "opus" tier |
| `GLM_SONNET_MODEL` | `glm-5.2` | Model for the "sonnet" tier |
| `GLM_HAIKU_MODEL` | `glm-4.7` | Model for the "haiku" tier |

**Change your key anytime:**

```console
$ echo 'NEW_KEY' > ~/.zai_key
```

## 🔒 Security

- 🙈 Your key lives **only** in `~/.zai_key` (`chmod 600`) — never in this repo, never in your dotfiles.
- 🛡️ `.gitignore` blocks `*.key` and `.zai_key` as a belt-and-suspenders safety net.
- 🧼 Nothing is hardcoded; the function reads the key fresh on every launch.

## 🧹 Uninstall

```console
$ ./uninstall.sh
```

Removes the shell hook and `~/.config/glm-code`. Leaves your `~/.zai_key` in place
(delete it yourself if you want a clean slate).

## 📝 License

[MIT](./LICENSE) — do whatever you like. Happy hacking! 🎉

<div align="center">
<sub>Not affiliated with Anthropic or Z.ai. Just a little glue between two great tools. 💛</sub>
</div>
