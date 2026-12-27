"""Make llm read its API keys from the system keyring instead of keys.json.

llm has no plugin hook for keys, so this replaces llm.load_keys, which
llm.get_key calls for every lookup. A key that the keyring lacks still comes
from keys.json when that file has it.
"""

import subprocess
from pathlib import Path

import llm

API_KEY = Path.home() / ".local/bin/api-key"

# llm key alias: name in the keyring
ALIASES = {
    "anthropic": "claude",
    "claude": "claude",
    "neuralwatt": "neuralwatt",
    "openai": "openai",
    "opencode": "opencode",
    "openrouter": "openrouter",
    "synthetic": "synthetic",
    "zai": "zai",
}

load_keys_file = llm.load_keys


class KeyringKeys(dict):
    """The keys.json contents, with each known alias looked up on first use."""

    def __init__(self, keys):
        super().__init__(keys)
        self.looked_up = set()

    def __contains__(self, alias):
        if alias in ALIASES and alias not in self.looked_up:
            self.looked_up.add(alias)
            try:
                result = subprocess.run(
                    [API_KEY, ALIASES[alias]], capture_output=True, text=True, timeout=30
                )
            except (OSError, subprocess.TimeoutExpired):
                pass
            else:
                if result.returncode == 0:
                    self[alias] = result.stdout.strip()
        return super().__contains__(alias)


def load_keys():
    return KeyringKeys(load_keys_file())


llm.load_keys = load_keys
