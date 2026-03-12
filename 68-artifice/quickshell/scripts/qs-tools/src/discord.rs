use crate::util;
use serde::{Deserialize, Serialize};
use std::fs;
use std::path::PathBuf;

#[derive(Deserialize, Serialize, Debug)]
#[serde(rename_all = "camelCase")]
pub struct ThemeColors {
    pub primary: String,
    pub text_on_background: String,
    pub text_on_primary: String,
}

fn hex_to_rgb(hex: &str) -> Option<(u8, u8, u8)> {
    let hex = hex.trim_start_matches('#');
    if hex.len() != 6 {
        return None;
    }
    let r = u8::from_str_radix(&hex[0..2], 16).ok()?;
    let g = u8::from_str_radix(&hex[2..4], 16).ok()?;
    let b = u8::from_str_radix(&hex[4..6], 16).ok()?;
    Some((r, g, b))
}

fn darken_rgb(rgb: (u8, u8, u8), factor: f32) -> (u8, u8, u8) {
    (
        (rgb.0 as f32 * factor) as u8,
        (rgb.1 as f32 * factor) as u8,
        (rgb.2 as f32 * factor) as u8,
    )
}

fn format_rgb(rgb: (u8, u8, u8)) -> String {
    format!("{}, {}, {}", rgb.0, rgb.1, rgb.2)
}

pub fn run_update() {
    let config_dir = util::config_dir();
    let theme_json_path = config_dir.join("theme/theme_colors.json");

    let theme: ThemeColors = match util::read_json(&theme_json_path) {
        Some(t) => t,
        None => {
            eprintln!("Error: Theme colors file not found at {:?}", theme_json_path);
            return;
        }
    };

    let p_rgb = hex_to_rgb(&theme.primary).unwrap_or((0, 0, 0));
    let t_rgb = hex_to_rgb(&theme.text_on_background).unwrap_or((255, 255, 255));
    let op_rgb = hex_to_rgb(&theme.text_on_primary).unwrap_or((0, 0, 0));

    let accent_rgb_val = darken_rgb(p_rgb, 0.6);
    let accent_rgb = format_rgb(accent_rgb_val);
    let on_accent_rgb = format_rgb(op_rgb);
    let text_rgb = format_rgb(t_rgb);
    let bg_rgb = "0, 0, 0";

    let css = format!(
        r#"/**
 * @name BasicBackground
 * @description Matching quickshell theme without altering the basic Layout of Discord
 * @author Zemmy
 * @version 1.0.5

 * 
 * @var text				transparencycolor_s		    "Transparency Color: [default] = 0, 0, 0"		0, 0, 0
 * @var range				transparencyalpha_s		    "Transparency Alpha: [default] = 0.15"			[0.15, 0, 1, 0.05]
 * @var text				bordercolor_s			    "Border Color: [default] = 0, 0, 0"			    0, 0, 0
 * @var range				messagetransparency_s		"Messages: [default] = 0.5, 0 = No Boxes"		[0.5, 0, 1, 0.05]
 * @var range				guildchanneltransparency_s	"Guilds/Channels: [default] = 0.15"			    [0.15, 0, 1, 0.05]
 * @var range				chatinputtransparency_s		"Chat Input: [default] = 0"				        [0, 0, 1, 0.05]
 * @var range				memberlisttransparency_s	"Memberlist: [default] = 0"				        [0, 0, 1, 0.05]
 * @var text				accentcolor_s			    "Accent Color: [default] = 88, 101, 242"		190, 78, 180
 * @var checkbox			settingsicons_s			    "User Settings Icons"					        1
 * @var text				font_s				        "General Font"						            "gg sans", "Noto Sans"
 * @var text				textshadow_s			    "Text Shadow: [default] = rgba(0, 0, 0, 0)"		rgba(0, 0, 0, 0)
 * @var text				background_s			    "Background: Can be an Image/Color/Gradient"	url(https://mwittrien.github.io/BetterDiscordAddons/Themes/BasicBackground/_res/background.jpg)
 * @var select				backgroundposition_s		"Background Position"					        ["center*", "top", "right", "bottom", "left"]
 * @var select				backgroundsize_s		    "Background Size"					            ["cover*", "contain", "auto"]
 * @var range				backgroundblur_s		    "Background Blur"					            [0, 0, 100, 1]
 * @var text				popout_s			        "Popups BG: Can be an Image/Color/Gradient"		var(--background)
 * @var select				popoutposition_s		    "Popups BG Position"					        ["center*", "top", "right", "bottom", "left"]
 * @var select				popoutsize_s			    "Popups BG Size"					            ["cover*", "contain", "auto"]
 * @var range				popoutblur_s			    "Popups BG Blur"					            [0, 0, 100, 1]
 * @var text				backdrop_s			        "Backdrop BG: Can be an Image/Color/Gradient"	rgba(0, 0, 0, 0.85)
 * @var select				backdropposition_s		    "Backdrop BG Position"					        ["center*", "top", "right", "bottom", "left"]
 * @var select				backdropsize_s			    "Backdrop BG Size"					            ["cover*", "contain", "auto"]
 * @var range				backdropblur_s			    "Backdrop BG Blur"					            [0, 0, 100, 1]
 * @var text				textbrightest_s			    "Text Color 1: [default] = 255, 255, 255"		255, 255, 255
 * @var text				textbrighter_s			    "Text Color 2: [default] = 222, 222, 222"		222, 222, 222
 * @var text				textbright_s			    "Text Color 3: [default] = 200, 200, 200"		200, 200, 200
 * @var text				textdark_s			        "Text Color 4: [default] = 160, 160, 160"		160, 160, 160
 * @var text				textdarker_s			    "Text Color 5: [default] = 125, 125, 125"		125, 125, 125
 * @var text				textdarkest_s			    "Text Color 6: [default] = 90, 90, 90"			90, 90, 90
 */

/* To change stuff like the colors, transparency and background image, change the variables inside the root {{}}, do NOT change the @import url() */

 @import url(https://mwittrien.github.io/BetterDiscordAddons/Themes/BasicBackground/BasicBackground.css);

:root {{
	--transparencycolor:		{bg_rgb};
	--transparencyalpha:		0.0;
	--bordercolor:			    {bg_rgb};
	--messagetransparency:		0.5;
	--guildchanneltransparency:	0.15;
	--chatinputtransparency:	0.0;
	--memberlisttransparency:	0.0;
	--accentcolor:			    {accent_rgb};
	
	--settingsicons:		    1;
	--font:				        "gg sans", "Noto Sans";
	--textshadow:			    transparent;
	
	--background:			    rgba({bg_rgb}, 0.7);
	--backgroundposition:		center;
	--backgroundsize:		    cover;
	--backgroundblur:		    0;
	
	--popout:			        var(--background);
	--popoutposition:		    var(--backgroundposition);
	--popoutsize:			    var(--backgroundsize);
	--popoutblur:			    var(--backgroundblur);
	
	--backdrop:			        rgba({bg_rgb}, 0.85);
	--backdropposition:		    center;
	--backdropsize:			    cover;
	--backdropblur:		        0;
	
    --textbrightest: 		    {text_rgb};
    --textbrighter: 		    {text_rgb};
    --textbright: 			    {text_rgb};
    --textdark: 			    160, 160, 160;
    --textdarker: 			    125, 125, 125;
    --textdarkest: 			    90, 90, 90;
	
	--version1_0_5:			    none;
}}

#app-mount {{
    background: transparent !important;
}}

body {{
    background: transparent !important;
}}

/* Fix for high vibrancy selections and contrast */
.selected-237_XF, .modeSelected-3mS39C .link-1_k96p {{
    background-color: rgba({accent_rgb}, 0.3) !important;
}}

.selected-237_XF *, .modeSelected-3mS39C .link-1_k96p *, .lookFilled-1H2q2S.colorBrand-2M3S39 {{
    color: rgb({on_accent_rgb}) !important;
}}

.lookFilled-1H2q2S.colorBrand-2M3S39 {{
    background-color: rgb({accent_rgb}) !important;
}}
"#,
        bg_rgb = bg_rgb,
        accent_rgb = accent_rgb,
        text_rgb = text_rgb,
        on_accent_rgb = on_accent_rgb
    );

    let output_path = dirs::home_dir()
        .unwrap_or_else(|| PathBuf::from("/"))
        .join(".config/vesktop/themes/quickshell.theme.css");

    if let Some(parent) = output_path.parent() {
        fs::create_dir_all(parent).ok();
    }

    if let Err(e) = fs::write(&output_path, css) {
        eprintln!("Error: Failed to write output CSS to {:?}: {}", output_path, e);
    } else {
        println!("Discord theme updated (Darker Accent) at {:?}", output_path);
    }
}
