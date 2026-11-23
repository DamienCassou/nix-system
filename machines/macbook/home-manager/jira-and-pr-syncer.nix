{
  config,
  lib,
  pkgs,
  ...
}:
{
  launchd.agents.jiraAndPrSyncer = {
    enable = true;
    config = {
      ProgramArguments = [
        (lib.getExe pkgs.nodejs_24)
        "${config.home.homeDirectory}/work/setup/wktaasc-finsit-ai-tools/Tools/JiraAndPRsSyncer/src/cli.js"
        "Damien-Cassou_wkl"
        "--github-token"
        (builtins.readFile ../../../secrets/WK_GITHUB)
        "--jira-email"
        "damien.cassou@wolterskluwer.com"
        "--jira-token"
        (builtins.readFile ../../../secrets/JIRA_AND_PR_SYNCER_JIRA_TOKEN)
        "--jira-scoped"
      ];
      ProcessType = "Background";
      StartCalendarInterval = lib.hm.darwin.mkCalendarInterval "hourly";
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/jiraAndPrSyncer/launchd-stdout.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/jiraAndPrSyncer/launchd-stderr.log";
    };
  };
}
