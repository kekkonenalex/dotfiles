#!/usr/bin/env bash
# Symlinks every folder under claude/skills into ~/.claude/skills.
set -euo pipefail

dotfiles="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
skills_src_dir="$dotfiles/claude/skills"
skills_dest_dir="$HOME/.claude/skills"

mkdir -p "$skills_dest_dir"

for src in "$skills_src_dir"/*/; do
    name="$(basename "$src")"
    link="$skills_dest_dir/$name"

    if [ -e "$link" ] || [ -L "$link" ]; then
        if [ -L "$link" ] && [ "$(readlink "$link")" = "${src%/}" ]; then
            echo "OK (already linked): $name"
            continue
        fi
        echo "SKIP (exists, not our symlink): $name -- remove it manually if you want to relink"
        continue
    fi

    ln -s "${src%/}" "$link"
    echo "linked $name"
done

# Link the whole claude/agents folder as ~/.claude/agents (subagent definitions).
agents_src="$dotfiles/claude/agents"
agents_link="$HOME/.claude/agents"
if [ -L "$agents_link" ] && [ "$(readlink "$agents_link")" = "$agents_src" ]; then
    echo "OK (already linked): agents"
elif [ -e "$agents_link" ] || [ -L "$agents_link" ]; then
    echo "SKIP (exists, not our symlink): ~/.claude/agents -- move its files into claude/agents, then remove it and re-run"
else
    ln -s "$agents_src" "$agents_link"
    echo "linked agents"
fi

# Make ~/.claude/CLAUDE.md import the shared claude/CLAUDE.md (same layout as on Windows,
# so the device file can also hold private, machine-only notes).
import_line="@~/dotfiles/claude/CLAUDE.md"
device_file="$HOME/.claude/CLAUDE.md"

if [ ! -e "$device_file" ]; then
    printf '%s\n\n# This device (private, not synced)\n\n- Describe this device here: personal or work laptop, OS, anything Claude should know only on this machine.\n' "$import_line" > "$device_file"
    echo "created $device_file (importing the shared CLAUDE.md)"
elif grep -qF "$import_line" "$device_file"; then
    echo "OK (already imports the shared CLAUDE.md): $device_file"
else
    cp "$device_file" "$device_file.prev"
    { printf '%s\n\n' "$import_line"; cat "$device_file.prev"; } > "$device_file"
    echo "added the import to the top of $device_file (old version saved as CLAUDE.md.prev)"
fi

# Install the Claude Code plugins listed in claude/plugins.txt. Both commands are no-ops when
# the marketplace or plugin is already there, so re-running the bootstrap is safe.
if ! command -v claude >/dev/null 2>&1; then
    echo "SKIP plugins: the claude CLI isn't on PATH. Install Claude Code, then re-run this script."
else
    while read -r plugin source _; do
        case "$plugin" in ''|'#'*) continue ;; esac
        if [ -n "${source:-}" ] && ! claude plugin marketplace add "$source" </dev/null >/dev/null; then
            echo "FAILED to add marketplace $source"
            continue
        fi
        if claude plugin install "$plugin" </dev/null >/dev/null; then
            echo "plugin ready: $plugin"
        else
            echo "FAILED to install plugin $plugin"
        fi
    done < "$dotfiles/claude/plugins.txt"
fi

# Install the third-party skills listed in claude/agent-skills.txt through the `skills` CLI.
# Only sources with at least one skill missing from ~/.claude/skills are fetched.
if [ ! -f "$dotfiles/claude/agent-skills.txt" ]; then
    echo "SKIP agent skills: claude/agent-skills.txt not found."
elif ! command -v npx >/dev/null 2>&1; then
    echo "SKIP agent skills: npx isn't on PATH. Install Node.js, then re-run this script."
else
    while read -r source names; do
        case "$source" in ''|'#'*) continue ;; esac
        args=()
        for name in $names; do
            if [ ! -e "$skills_dest_dir/$name" ] && [ ! -L "$skills_dest_dir/$name" ]; then
                args+=(--skill "$name")
            fi
        done
        if [ "${#args[@]}" -eq 0 ]; then
            echo "OK (already installed): $source"
            continue
        fi
        if npx -y skills@latest add "$source" "${args[@]}" --agent claude-code --global --yes </dev/null >/dev/null; then
            echo "skills ready: $source"
        else
            echo "FAILED to install skills from $source"
        fi
    done < "$dotfiles/claude/agent-skills.txt"
fi

# Register the MCP servers listed in claude/mcp.txt at user scope (skipped when already present).
if [ ! -f "$dotfiles/claude/mcp.txt" ]; then
    echo "SKIP MCP servers: claude/mcp.txt not found."
elif ! command -v claude >/dev/null 2>&1; then
    echo "SKIP MCP servers: the claude CLI isn't on PATH. Install Claude Code, then re-run this script."
elif ! command -v node >/dev/null 2>&1; then
    echo "SKIP MCP servers: node isn't on PATH (needed to read ~/.claude.json)."
else
    while read -r name env_spec server_command; do
        case "$name" in ''|'#'*) continue ;; esac
        if node -e 'const c=require(process.argv[1]);process.exit(c.mcpServers&&c.mcpServers[process.argv[2]]?0:1)' "$HOME/.claude.json" "$name" 2>/dev/null; then
            echo "OK (already registered): MCP $name"
            continue
        fi
        env_flags=()
        if [ "$env_spec" != "-" ]; then
            IFS=',' read -ra pairs <<< "$env_spec"
            for pair in "${pairs[@]}"; do env_flags+=(-e "$pair"); done
        fi
        # shellcheck disable=SC2086
        if claude mcp add "$name" --scope user ${env_flags[@]+"${env_flags[@]}"} -- $server_command </dev/null >/dev/null; then
            echo "MCP ready: $name"
        else
            echo "FAILED to register MCP server $name"
        fi
    done < "$dotfiles/claude/mcp.txt"
fi
