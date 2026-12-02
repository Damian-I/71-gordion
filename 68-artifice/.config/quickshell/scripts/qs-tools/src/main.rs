mod audio;
mod discord;
mod audio_settings;
mod clipboard;
mod emoji;
mod notifications;
mod updates;
mod util;
mod wallpaper;
mod sysmon;
mod monitors;
mod wifi;
mod lyrics;
mod layout;
mod colorpicker;
mod controlcenter;
mod workspace;



use clap::{Parser, Subcommand};

#[derive(Parser)]
#[command(name = "qs-tools", about = "Quickshell backend tools")]
struct Cli {
    #[command(subcommand)]
    command: Commands,
}

#[derive(Subcommand)]
enum Commands {
    /// Audio device monitoring
    Audio {
        #[command(subcommand)]
        cmd: AudioCmd,
    },
    /// Audio device visibility settings
    AudioSettings {
        #[command(subcommand)]
        cmd: Option<AudioSettingsCmd>,
    },
    /// Clipboard management
    Clipboard {
        #[command(subcommand)]
        cmd: ClipboardCmd,
    },
    /// Notification management
    Notifications {
        #[command(subcommand)]
        cmd: NotificationCmd,
    },
    /// System update checking
    Updates {
        #[command(subcommand)]
        cmd: UpdateCmd,
    },
    /// Wallpaper management
    Wallpaper {
        #[command(subcommand)]
        cmd: WallpaperCmd,
    },
    /// Discord theme management
    Discord {
        #[command(subcommand)]
        cmd: DiscordCmd,
    },
    /// Emoji search and management
    Emoji {
        #[command(subcommand)]
        cmd: EmojiCmd,
    },
    /// System monitor daemon
    Sysmon,
    /// Monitor management
    Monitors {
        #[command(subcommand)]
        cmd: MonitorsCmd,
    },
    /// Wifi management
    Wifi {
        #[command(subcommand)]
        cmd: WifiCmd,
    },
    /// Lyrics management
    Lyrics {
        #[arg(long)]
        artist: String,
        #[arg(long)]
        title: String,
    },
    /// Layout management
    Layout {
        #[command(subcommand)]
        cmd: LayoutCmd,
    },
    /// Color picker management
    Colorpicker {
        #[command(subcommand)]
        cmd: ColorpickerCmd,
    },
    /// Control center queries and actions
    #[command(name = "controlcenter", alias = "control-center")]
    ControlCenter {
        #[command(subcommand)]
        cmd: ControlCenterCmd,
    },
    /// Create and remove workspaces on the focused monitor
    Workspace {
        #[command(subcommand)]
        cmd: WorkspaceCmd,
    },
}

#[derive(Subcommand)]
enum WorkspaceCmd {
    /// Create a workspace on the focused monitor and switch to it
    Add,
    /// Remove the current dynamic workspace, moving its windows to the previous one
    Remove,
}

#[derive(Subcommand)]
enum ControlCenterCmd {
    Keybinds,
    Info,
    #[command(alias = "action")]
    Actions {
        action: String,
    },
}

#[derive(Subcommand)]
enum ColorpickerCmd {
    /// Copy color value string to clipboard and send notification
    Copy {
        #[arg(long)]
        value: String,
    },
}


#[derive(Subcommand)]
enum LayoutCmd {
    /// Toggle layout between scrolling and dwindle
    Toggle,
    /// Handle mouse wheel scroll in layout
    Scroll {
        direction: String,
    },
    /// Get current layout name
    Status,
}

#[derive(Subcommand)]
enum WifiCmd {
    /// Scan wifi networks
    Scan,
    /// List available networks in JSON
    List,
    /// Connect to a wifi network
    Connect {
        ssid: String,
        passphrase: Option<String>,
    },
    /// Disconnect from wifi
    Disconnect,
    /// Forget a known network
    Forget {
        ssid: String,
    },
}

#[derive(Subcommand)]
enum MonitorsCmd {
    /// List all monitors (JSON)
    List,
    /// Set a monitor config
    Set {
        #[arg(long)]
        output: String,
        #[arg(long)]
        mode: String,
        #[arg(long)]
        position: String,
        #[arg(long)]
        scale: f64,
        #[arg(long, default_value_t = 0)]
        transform: i32,
    },
    /// Set the primary monitor and re-anchor all positions around it
    Primary {
        #[arg(long)]
        output: String,
    },
}

#[derive(Subcommand)]
enum AudioCmd {
    /// Get current audio state (one-shot)
    State,
    /// Continuously monitor audio state
    Loop,
}

#[derive(Subcommand)]
enum AudioSettingsCmd {
    /// Hide a device
    Hide { name: String },
    /// Unhide a device
    Unhide { name: String },
}

#[derive(Subcommand)]
enum ClipboardCmd {
    /// Handle clipboard change event
    HandleChange,
    /// Load clipboard history
    Load,
    /// Copy an entry to clipboard
    Copy {
        #[arg(long)]
        id: String,
    },
    /// Delete an entry
    Delete {
        #[arg(long)]
        id: String,
    },
    /// Toggle pin on an entry
    Pin {
        #[arg(long)]
        id: String,
    },
    /// Clear unpinned history
    Clear,
}

#[derive(Subcommand)]
enum NotificationCmd {
    /// Load all notifications
    Load,
    /// Save a new notification
    Save {
        #[arg(long)]
        id: String,
        #[arg(long)]
        app_name: String,
        #[arg(long)]
        summary: String,
        #[arg(long)]
        body: String,
        #[arg(long)]
        image_path: Option<String>,
    },
    /// Dump notifications from JSON
    Dump {
        #[arg(long)]
        data: String,
    },
    /// Copy text to clipboard
    Copy {
        #[arg(long)]
        text: String,
    },
    /// Toggle read status
    MarkRead {
        #[arg(long, num_args = 1..)]
        ids: Vec<String>,
    },
    /// Delete a notification
    Delete {
        #[arg(long, num_args = 1..)]
        ids: Vec<String>,
    },
    /// Clear all notifications
    Clear,
}

#[derive(Subcommand)]
enum UpdateCmd {
    /// Check for available updates
    Check,
    /// Run system update
    Update {
        /// Optional specific packages
        packages: Vec<String>,
    },
}

#[derive(Subcommand)]
enum WallpaperCmd {
    /// List available wallpapers
    List,
    /// Get current wallpaper path
    Get,
    /// Set wallpaper and generate theme
    Set { path: String },
    /// Generate theme from current wallpaper
    GenerateTheme,
    /// Manage configuration
    Config {
        #[arg(long)]
        get: bool,
        #[arg(long)]
        set_shuffle: Option<bool>,
        #[arg(long)]
        set_interval: Option<u32>,
        #[arg(long)]
        set_transition: Option<String>,
        #[arg(long)]
        set_transition_shuffle: Option<bool>,
    },
}

#[derive(Subcommand)]
enum EmojiCmd {
    /// Search emojis by keyword
    Search {
        /// Search query
        query: String,
    },
    /// List all emojis
    List,
    /// Re-download emoji data from Unicode
    Update,
}

#[derive(Subcommand)]
enum DiscordCmd {
    /// Update Discord theme from Quickshell colors
    Update,
}

fn main() {
    let cli = Cli::parse();

    match cli.command {
        Commands::Audio { cmd } => match cmd {
            AudioCmd::State => audio::run_state(),
            AudioCmd::Loop => audio::run_loop(),
        },
        Commands::AudioSettings { cmd } => match cmd {
            None => audio_settings::run_load(),
            Some(AudioSettingsCmd::Hide { name }) => audio_settings::run_hide(&name),
            Some(AudioSettingsCmd::Unhide { name }) => audio_settings::run_unhide(&name),
        },
        Commands::Clipboard { cmd } => match cmd {
            ClipboardCmd::HandleChange => clipboard::run_handle_change(),
            ClipboardCmd::Load => clipboard::run_load(),
            ClipboardCmd::Copy { id } => clipboard::run_copy(&id),
            ClipboardCmd::Delete { id } => clipboard::run_delete(&id),
            ClipboardCmd::Pin { id } => clipboard::run_pin(&id),
            ClipboardCmd::Clear => clipboard::run_clear(),
        },
        Commands::Notifications { cmd } => match cmd {
            NotificationCmd::Load => notifications::run_load(),
            NotificationCmd::Save { id, app_name, summary, body, image_path } => {
                notifications::run_save(&id, &app_name, &summary, &body, image_path.as_deref());
            }
            NotificationCmd::Dump { data } => notifications::run_dump(&data),
            NotificationCmd::Copy { text } => notifications::run_copy(&text),
            NotificationCmd::MarkRead { ids } => notifications::run_mark_read(&ids),
            NotificationCmd::Delete { ids } => notifications::run_delete(&ids),
            NotificationCmd::Clear => notifications::run_clear(),
        },
        Commands::Updates { cmd } => match cmd {
            UpdateCmd::Check => updates::run_check(),
            UpdateCmd::Update { packages } => updates::run_update(&packages),
        },
        Commands::Wallpaper { cmd } => match cmd {
            WallpaperCmd::List => wallpaper::run_list(),
            WallpaperCmd::Get => wallpaper::run_get(),
            WallpaperCmd::Set { path } => wallpaper::run_set(&path),
            WallpaperCmd::GenerateTheme => wallpaper::run_generate_theme(),
            WallpaperCmd::Config {
                get,
                set_shuffle,
                set_interval,
                set_transition,
                set_transition_shuffle,
            } => {
                if get {
                    wallpaper::run_config_get();
                } else {
                    wallpaper::run_config_set(
                        set_shuffle,
                        set_interval,
                        set_transition,
                        set_transition_shuffle,
                    );
                }
            }
        },
        Commands::Discord { cmd } => match cmd {
            DiscordCmd::Update => discord::run_update(),
        },
        Commands::Emoji { cmd } => match cmd {
            EmojiCmd::Search { query } => emoji::run_search(&query),
            EmojiCmd::List => emoji::run_list(),
            EmojiCmd::Update => emoji::run_update(),
        },
        Commands::Sysmon => sysmon::run(),
        Commands::Monitors { cmd } => match cmd {
            MonitorsCmd::List => {
                let list = monitors::list_monitors();
                println!("{}", serde_json::to_string(&list).unwrap());
            }
            MonitorsCmd::Set { output, mode, position, scale, transform } => {
                if let Err(e) = monitors::set_monitor(&output, &mode, &position, scale, transform) {
                    eprintln!("Error setting monitor: {}", e);
                    std::process::exit(1);
                }
            }
            MonitorsCmd::Primary { output } => {
                if let Err(e) = monitors::set_primary(&output) {
                    eprintln!("Error setting primary monitor: {}", e);
                    std::process::exit(1);
                }
            }
        },
        Commands::Wifi { cmd } => match cmd {
            WifiCmd::Scan => wifi::scan(),
            WifiCmd::List => wifi::list(),
            WifiCmd::Connect { ssid, passphrase } => wifi::connect(&ssid, passphrase.as_deref()),
            WifiCmd::Disconnect => wifi::disconnect(),
            WifiCmd::Forget { ssid } => wifi::forget(&ssid),
        },
        Commands::Lyrics { artist, title } => {
            lyrics::run_get_lyrics(&artist, &title);
        }
        Commands::Layout { cmd } => match cmd {
            LayoutCmd::Toggle => layout::toggle_layout(),
            LayoutCmd::Scroll { direction } => layout::handle_scroll(&direction),
            LayoutCmd::Status => println!("{}", layout::get_layout()),
        },
        Commands::Colorpicker { cmd } => match cmd {
            ColorpickerCmd::Copy { value } => colorpicker::copy_color(&value),
        },
        Commands::ControlCenter { cmd } => match cmd {
            ControlCenterCmd::Keybinds => controlcenter::run_keybinds(),
            ControlCenterCmd::Info => controlcenter::run_info(),
            ControlCenterCmd::Actions { action } => controlcenter::run_action(&action),
        },
        Commands::Workspace { cmd } => match cmd {
            WorkspaceCmd::Add => workspace::add(),
            WorkspaceCmd::Remove => workspace::remove(),
        },
    }
}
