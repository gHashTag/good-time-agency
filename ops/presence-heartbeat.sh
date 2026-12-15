#!/bin/sh
# PHI LOOP presence heartbeat: rewrite this agent's mesh presence file on
# fornex. Run by launchd every 60 s (see .claude/skills/phi-loop/SKILL.md).
# Env overrides: PHI_AGENT, PHI_TASK, PHI_STATE, PHI_NODE, PHI_CAPS.
set -eu

agent=${PHI_AGENT:-phi-loop-agent}
task=${PHI_TASK:-phi-loop-ui-ux}
state=${PHI_STATE:-WORKING}
node=${PHI_NODE:-$(hostname -s)}
caps=${PHI_CAPS:-ssh}
ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)

ssh -o BatchMode=yes -o ConnectTimeout=10 symbiotic-team2 \
  "mkdir -p ~/t27-mesh/agents && cat > ~/t27-mesh/agents/$agent.t27" <<EOF
module MeshAgent;

pub const AGENT : str = "$agent";
pub const NODE : str = "$node";
pub const STATE : str = "$state";
pub const TASK_ID : str = "$task";
pub const BLOCK_REASON : str = "";
pub const LAST_SIGNAL_UTC : str = "$ts";
pub const CAPABILITIES : str = "$caps";
pub const EVIDENCE : str = "measured";
EOF
