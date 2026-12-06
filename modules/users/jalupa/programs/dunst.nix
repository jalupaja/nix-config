{ globals, theme, ... }:
{
  services.dunst = {
    enable = true;
    settings = {  
      global = {    
        width = 300;    
        height = 300;    
        offset = "10x50";    
        origin = "top-right";    
        follow = "keyboard";
        # doesn't work 
        #transparency = 10;
        frame_color = "#${theme.color_second}99";
        corner_radius = 10;
        font = "${theme.font}";  
        notification_limit = 0;
        padding = 9;
        horizontal_padding = 8;
        text_icon_padding = 0;
        frame_width = 3;
        separator_color = "frame";

        icon_position = "left";
        max_icon_size = 40;
      };  
      urgency_low = {    
        background = "#${theme.background}99";
        foreground = "#${theme.foreground}";
        timeout = 3;  
      };
      urgency_normal = {    
        background = "#${theme.background}99";
        foreground = "#${theme.foreground}";
        timeout = 3;
      };
      urgency_critical = {    
        background = "#900000ff";    
        foreground = "#ffffffff";    
        frame_color = "#ff0000";
        timeout = 10;  
      };
      terminal_timeout = {
        appname = globals.term;
        match_dbus_timeout = 0;
        override_dbus_timeout = 3;
      };
    } // builtins.mapAttrs (_: filter: filter // {
      frame_color = "#ffbf00";
      override_dbus_timeout = 0;
    }) {
      terminal_timeout_approval_codex = { summary = "Approval requested:*"; };
      terminal_timeout_approval_claude_summary = { summary = "Claude needs your permission*"; };
      terminal_timeout_approval_claude_body = { body = "Claude needs your permission*"; };
      terminal_timeout_approval_opencode_summary = { summary = "Permission needs input*"; };
      terminal_timeout_approval_opencode_body = { body = "Permission needs input*"; };
    };
  };
}
