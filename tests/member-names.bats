#!/usr/bin/env bats
# The installed receiver is a prompt. Exercise its shipped constraints and templates.

setup() {
  cd "$BATS_TEST_DIRNAME/.."
}

@test "nashu retains VIGIL and its declared skill set" {
  jq -e '.name == "nashu" and .methodology == "VIGIL"' manifest.json
  grep -Fx 'name: nashu' PERSONA.md
  grep -Fx 'methodology: VIGIL' PERSONA.md
  for skill in $(jq -r '.skills | keys[]' manifest.json); do
    grep -Fx "name: nashu-$skill" "skills/$skill/SKILL.md"
    grep -F 'methodology: VIGIL' "skills/$skill/SKILL.md"
  done
}

@test "each sender profile accepts the previous and current IDs only" {
  jq -e '[.. | objects | .eidolon? | select(.) | .enum] == [["nashu","vigil"]]' schemas/ecl/root-cause-report.v2.json
  jq -e '[.. | objects | .eidolon? | select(.) | .const] == ["vigil"]' schemas/ecl/root-cause-report.v1.json
}

@test "Nashu sends an escalation to Ignis while IDG remains a graph field" {
  jq -e '.from.eidolon == "nashu" and .to.eidolon == "ignis" and .performative == "ESCALATE"' templates/escalation-brief.envelope.json
  jq -e '.properties.idg_summary["$ref"] == "#/$defs/idg_summary" and
    (."$defs".handoff.properties.primary_recipient.enum | contains(["Orran","IDG","Ignis","FORGE"]))' schemas/root-cause-report.v2.json
  grep -Fx 'to: orran' schemas/ecl/contracts/nashu-to-orran.yaml
}
