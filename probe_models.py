#!/usr/bin/env python3
"""Detect local OpenAI-compatible model servers and build the launch menu.

Writes two files into home/ for the launcher .bat:
  - .model_menu_display.txt : plain lines to `type` as the menu
  - .model_menu.txt         : SELECT|KIND|VALUE1|VALUE2  (machine map)

KIND=local  -> VALUE1 = endpoint base URL, VALUE2 = full model id,
                          VALUE3 = friendly label (from home/model_aliases.txt)
KIND=api    -> VALUE1 = configured provider name, VALUE2 = key name (or '-'),
                          VALUE3 = friendly label (from home/model_aliases.txt)
KIND=custom -> VALUE1 = '-' (launcher prompts for provider name)

A port is only listed when GET /v1/models returns a usable model id, so the
menu never shows dead or someone-else's hard-coded ports.
"""
import concurrent.futures
import json
import os
import sys
import urllib.request

# Common local-LLM server ports: llama.cpp / Ollama / vLLM / LM Studio /
# text-generation-webui ... Users can add their own in home/probe_ports.txt.
DEFAULT_PORTS = [
    8080, 8000, 8001, 5000, 5001, 11434, 1234, 1233, 8081, 8083,
    5090, 5091, 9000, 9001, 7860, 8010, 8020, 3000, 1337,
]

# Fixed cloud provider menu entries (need a KEY in home/.env).
API_ENTRIES = [
    ("DeepSeek Chat - deepseek-chat", "bc-deepseek-chat", "DEEPSEEK"),
    ("OpenAI GPT-4o - gpt-4o", "bc-openai-gpt4o", "OPENAI"),
    ("Qwen Plus - qwen-plus", "bc-qwen-plus", "DASHSCOPE"),
    ("Kimi - moonshot-v1-8k", "bc-kimi", "MOONSHOT"),
    ("GLM - glm-4-plus", "bc-glm", "ZHIPU"),
]

HERE = os.path.dirname(os.path.abspath(__file__))
HOME = os.path.join(HERE, "home")
TIMEOUT = float(os.environ.get("BOLINGCODE_PROBE_TIMEOUT", "1.2"))


def extra_ports():
    path = os.path.join(HOME, "probe_ports.txt")
    out = []
    if not os.path.exists(path):
        return out
    try:
        with open(path, "r", encoding="utf-8-sig") as fh:
            for line in fh:
                line = line.strip()
                if not line or line.startswith("#"):
                    continue
                token = line.rsplit("/", 1)[-1].split(":")[-1]
                digits = "".join(c for c in token if c.isdigit())
                if digits and 1 <= int(digits) <= 65535:
                    out.append(int(digits))
    except Exception:
        pass
    return out


def probe(port):
    url = "http://127.0.0.1:%d/v1/models" % port
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "bolingcode-probe"})
        with urllib.request.urlopen(req, timeout=TIMEOUT) as resp:
            data = json.loads(resp.read(1_000_000).decode("utf-8", "replace"))
        ids = []
        for m in (data.get("data") or []):
            mid = m.get("id") if isinstance(m, dict) else (m if isinstance(m, str) else "")
            if mid and isinstance(mid, str):
                ids.append(mid)
        return (port, ids[0]) if ids else None
    except Exception:
        return None


def display_name(model_id):
    return model_id.replace("\\", "/").rsplit("/", 1)[-1] or model_id


def model_aliases():
    """Read display aliases keyed by local PORT or cloud PROVIDER.

    A local llama.cpp/vLLM server reports the full gguf path as its /v1/models
    id, and a cloud provider reports an internal name such as bc-glm. The
    launcher passes --model-label so the footer shows a real model name with
    its version instead of a short nickname or an internal provider id.
    """
    path = os.path.join(HOME, "model_aliases.txt")
    out = {}
    if not os.path.exists(path):
        return out
    try:
        with open(path, "r", encoding="utf-8-sig") as fh:
            for line in fh:
                line = line.strip()
                if not line or line.startswith("#"):
                    continue
                key, sep, name = line.partition("=")
                if not sep:
                    key, sep, name = line.partition("|")
                if sep and key.strip() and name.strip():
                    out[key.strip()] = name.strip()
    except Exception:
        pass
    return out


def main():
    ports = []
    for p in DEFAULT_PORTS + extra_ports():
        if p not in ports:
            ports.append(p)
    results = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=min(24, len(ports))) as pool:
        for r in pool.map(probe, ports):
            if r:
                results.append(r)
    results.sort()

    display = []
    mapping = []
    aliases = model_aliases()
    idx = 1
    for port, model in results:
        disp = aliases.get(str(port), display_name(model))
        display.append("  [%d] %-6s - %s" % (idx, port, disp))
        mapping.append("%d|local|http://127.0.0.1:%d/v1|%s|%s" % (idx, port, model, disp))
        idx += 1

    api_start = idx
    for label, provider, key in API_ENTRIES:
        disp = aliases.get(provider, label)
        display.append("  [%d] %s" % (idx, disp))
        mapping.append("%d|api|%s|%s|%s" % (idx, provider, key, disp))
        idx += 1

    display.append("  [c] Custom provider name (type it)")
    mapping.append("c|custom|-|-")
    display.append("  [0] Default model")
    mapping.append("0|default|-|-")

    os.makedirs(HOME, exist_ok=True)
    with open(os.path.join(HOME, ".model_menu_display.txt"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(display) + "\n")
    with open(os.path.join(HOME, ".model_menu.txt"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(mapping) + "\n")
    with open(os.path.join(HOME, ".model_count.txt"), "w", encoding="utf-8") as fh:
        fh.write("%d\n%d\n" % (len(results), api_start))

    print("detected %d local model port(s)" % len(results))
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:
        print("[probe error] %s" % exc, file=sys.stderr)
        sys.exit(1)
