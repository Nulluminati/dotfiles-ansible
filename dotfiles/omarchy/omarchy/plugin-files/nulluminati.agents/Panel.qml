import QtQuick
import Quickshell
import qs.Commons
import qs.plugins.agents as BuiltIn

// The built-in Agents panel, which stays Omarchy's and updates with it. Only
// the lines that it opens in OpenCode differ: they open in pi. The functions
// below replace the built-in ones of the same name.
BuiltIn.Panel {
  id: root

  readonly property var piProviders: ["neuralwatt", "opencode", "openrouter", "synthetic", "zai"]

  function opensInPi(line) {
    return !!line && !line.localModel && piProviders.indexOf(line.providerId) >= 0
  }

  function opensInAgent(line) {
    return !!line && (opensInPi(line) || keyProviders.indexOf(line.providerId) >= 0)
  }

  function defaultIdFor(line) {
    if (!line) return ""
    if (line.providerId === "local") return "local"
    if (opensInPi(line)) return "pi"
    return opensInAgent(line) ? "opencode" : harnessFor(line)
  }

  function runLine(line, kind) {
    if (!launches(line)) return
    var command = [kind ? "omarchy-agent-make" : "omarchy-agent"]
    if (line.localModel) command.push("--local-model", line.localModel.target)
    else if (opensInPi(line)) command = kind ? ["omarchy-agent-make", "--agent", "pi"] : ["pi-provider", line.providerId]
    else if (opensInAgent(line)) command.push("--provider", line.providerId)
    else command.push("--agent", harnessFor(line))
    if (kind) command.push(kind)
    if (command[1] === "--agent" && line.account && !line.account.active)
      command = ["bash", "-c", 'omarchy-agent-account-use "$1" "$2" >/dev/null && exec "${@:3}"',
                 "run-line", line.providerId, String(line.account.id)].concat(command)
    Util.execArgv(command)
    root.close()
  }

  // The built-in panel has no mark for these.
  function iconCandidatesForProvider(line, surfaceColor) {
    var id = line ? line.iconId || line.providerId : ""
    if (id === "anthropic") id = "claude"
    var light = Util.luminance(surfaceColor || Color.background) >= 0.5
    if (["neuralwatt", "typesafe"].indexOf(id) >= 0) return [Qt.resolvedUrl(id + (light ? "-light.svg" : ".svg"))]
    var assets = "file://" + Quickshell.env("OMARCHY_PATH") + "/shell/plugins/agents/assets/" + id
    return (light ? [assets + "-light.svg"] : []).concat(id ? [assets + ".svg"] : [])
  }
}
