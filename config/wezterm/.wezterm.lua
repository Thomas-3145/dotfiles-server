local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()
local home = wezterm.home_dir

-- =========================================================
-- UTSEENDE: svart bakgrund, hög kontrast
-- =========================================================
config.font_size = 12.0
config.window_decorations = "RESIZE"

-- Lyfter texten från botten
config.window_padding = {
  left = 0,
  right = 0,
  top = 0,
  bottom = 27,
}

-- Tona ner inaktiva splits
config.inactive_pane_hsb = {
  saturation = 0.8,
  brightness = 0.8,
}

-- =========================================================
-- FÄRGER
-- =========================================================
config.colors = {
  background = '#000000',
  foreground = '#ffffff', -- Kritvit text

  -- Markör (Giftgrön för att synas bra)
  cursor_bg = '#00ff00',
  cursor_fg = '#000000',
  cursor_border = '#00ff00',

  selection_fg = '#ffffff',
  selection_bg = '#44475a', -- Mörkgrå markering

  -- Färger för Quick Select (Ctrl+Shift+Space) och Sök (Ctrl+Shift+F)
  quick_select_label_bg = { Color = '#ff00ff' }, -- Skarp rosa etikett
  quick_select_label_fg = { Color = '#000000' }, -- Svart text på etiketten
  quick_select_match_bg = { Color = '#44475a' }, -- Mörkgrå bakgrund på matchad text
  quick_select_match_fg = { Color = '#00ffff' }, -- Cyan text på matchad text

  copy_mode_active_highlight_bg = { Color = '#00ff00' }, -- Giftgrön aktiv markering
  copy_mode_active_highlight_fg = { Color = '#000000' },
  copy_mode_inactive_highlight_bg = { Color = '#44475a' },
  copy_mode_inactive_highlight_fg = { Color = '#ffffff' },

  -- ANSI-färger
  ansi = {
    '#444444', -- Black
    '#ff0000', -- Red (REN RÖD)
    '#50fa7b', -- Green (DRACULA GRÖN - mjuk och matt)
    '#ffff00', -- Yellow (REN GUL)
    '#bd93f9', -- Blue (DRACULA LILA - För mappar!)
    '#ff00ff', -- Magenta (REN ROSA)
    '#00ffff', -- Cyan (REN CYAN)
    '#ffffff', -- White
  },

  brights = {
    '#777777', -- Bright Black
    '#ff3333', -- Bright Red
    '#5aff8f', -- Bright Green (ljusare Dracula-grön)
    '#ffff33', -- Bright Yellow
    '#d6acff', -- Bright Blue (LJUSLILA TEXT)
    '#ff33ff', -- Bright Magenta
    '#33ffff', -- Bright Cyan
    '#ffffff', -- Bright White
  },

  -- Flikraden
  tab_bar = {
    background = '#000000',

    active_tab = {
      bg_color = '#000000',
      fg_color = '#f8f8f2',
      intensity = 'Bold',
    },

    inactive_tab = {
      bg_color = '#000000',
      fg_color = '#6272a4',
    },

    new_tab = {
      bg_color = '#000000',
      fg_color = '#f8f8f2',
    },
  },
}

-- =========================================================
-- FUNKTIONER
-- =========================================================
config.scrollback_lines = 50000

-- Quick Select-mönster (CTRL+SHIFT+Space) — DevOps-specifik text
-- Läggs till WezTerms inbyggda mönster (URL:er, sökvägar, hashar) — inget tappas.
config.quick_select_patterns = {
  -- Hela sudo-kommandot till radens slut (stannar vid ` och ramtecknet │)
  '\\bsudo [^`│\\n]*[^`│\\s]',

  -- Tidsstämplar, hela på en gång (inbyggda [0-9]{4,} tar annars bara året)
  -- ISO/loggar: 2026-12-07T20:35:52.589Z, 2026-12-07 20:35:52,123
  '[0-9]{4}-[0-9]{2}-[0-9]{2}[T ][0-9]{2}:[0-9]{2}:[0-9]{2}(?:[.,][0-9]+)?(?:Z|[+-][0-9]{2}:?[0-9]{2})?',
  -- journalctl/syslog: Dec 07 20:35:52
  '[A-Za-z]{3} [ 0-9]?[0-9] [0-9]{2}:[0-9]{2}:[0-9]{2}',

  -- systemd-enheter (nginx.service, daily-update.timer) — för journalctl -u
  '[A-Za-z0-9@._-]+\\.(?:service|timer|socket|mount|target|path|slice)',

  -- IP:port (10.0.0.5:8443). Inbyggda mönster tar redan IP, UUID, URL, sökväg och hash.
  '[0-9]{1,3}\\.[0-9]{1,3}\\.[0-9]{1,3}\\.[0-9]{1,3}:[0-9]{1,5}',

  -- Kubernetes Pod-namn (t.ex. frontend-app-8594b9588d-x9q2z)
  '[a-z0-9-]+-[a-z0-9]{8,10}-[a-z0-9]{5}',

  -- MAC-adresser
  '[0-9a-fA-F]{2}:[0-9a-fA-F]{2}:[0-9a-fA-F]{2}:[0-9a-fA-F]{2}:[0-9a-fA-F]{2}:[0-9a-fA-F]{2}',
}

-- =========================================================
-- KNAPPAR
-- =========================================================
-- Fullskärmsprogram (hx, micro) får tangenten själva, annars körs action.
-- Shift+pilar: micro markerar text. Alt+s: hx delar markeringen till en per rad.
local function unless_fullscreen(key, mods, action)
  return wezterm.action_callback(function(window, pane)
    window:perform_action(pane:is_alt_screen_active() and act.SendKey { key = key, mods = mods } or action, pane)
  end)
end

-- Trippelklick markerar hela kommandots utdata i stället för en rad
config.mouse_bindings = {
  {
    event = { Down = { streak = 3, button = 'Left' } },
    action = act.SelectTextAtMouseCursor 'SemanticZone',
  },
}

config.keys = {
  -- Splitta fönster (vim-riktning: h/j/i/l = vänster/ner/upp/höger)
  { key = 'h', mods = 'ALT', action = act.SplitPane { direction = 'Left' } },
  { key = 'j', mods = 'ALT', action = act.SplitPane { direction = 'Down' } },
  { key = 'i', mods = 'ALT', action = act.SplitPane { direction = 'Up' } },
  { key = 'l', mods = 'ALT', action = act.SplitPane { direction = 'Right' } },

  -- Stäng pane: ALT+q. CTRL+w lämnas till zsh (radera tecken, 2x på tom rad = exit)
  { key = 'q', mods = 'ALT', action = act.CloseCurrentPane { confirm = true } },

  -- Navigera
  { key = 'LeftArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Left' },
  { key = 'RightArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Right' },
  { key = 'UpArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Up' },
  { key = 'DownArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Down' },

  -- Flikar (obs: CTRL+pilar skuggar ord-hopp på kommandoraden — använd ALT+b/f där)
  { key = 't', mods = 'CTRL', action = act.SpawnTab 'CurrentPaneDomain' },
  { key = 'RightArrow', mods = 'CTRL', action = act.ActivateTabRelative(1) },
  { key = 'LeftArrow', mods = 'CTRL', action = act.ActivateTabRelative(-1) },
  { key = 'Tab', mods = 'CTRL', action = act.ActivateTabRelative(1) },
  { key = 'Tab', mods = 'CTRL|SHIFT', action = act.ActivateTabRelative(-1) },

  -- Resize panes (CTRL+SHIFT+Arrows)
  { key = 'LeftArrow', mods = 'CTRL|SHIFT', action = act.AdjustPaneSize { 'Left', 5 } },
  { key = 'RightArrow', mods = 'CTRL|SHIFT', action = act.AdjustPaneSize { 'Right', 5 } },
  { key = 'UpArrow', mods = 'CTRL|SHIFT', action = act.AdjustPaneSize { 'Up', 5 } },
  { key = 'DownArrow', mods = 'CTRL|SHIFT', action = act.AdjustPaneSize { 'Down', 5 } },

  -- Zoom toggle (fullscreen en pane)
  { key = 'z', mods = 'ALT', action = act.TogglePaneZoomState },

  -- Rensa skärm + historik
  { key = 'k', mods = 'CTRL|SHIFT', action = act.ClearScrollback 'ScrollbackAndViewport' },

  -- Hoppa till förra / nästa prompt
  { key = 'UpArrow', mods = 'SHIFT', action = unless_fullscreen('UpArrow', 'SHIFT', act.ScrollToPrompt(-1)) },
  { key = 'DownArrow', mods = 'SHIFT', action = unless_fullscreen('DownArrow', 'SHIFT', act.ScrollToPrompt(1)) },

  -- Öppna sök
  { key = 'f', mods = 'CTRL|SHIFT', action = act.Search { CaseInSensitiveString = '' } },

  -- Workspaces (projektväxlare)
  {
    key = 'w',
    mods = 'ALT',
    action = act.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES' },
  },
  {
    key = 'W',
    mods = 'ALT|SHIFT',
    action = act.PromptInputLine {
      description = wezterm.format {
        { Attribute = { Intensity = 'Bold' } },
        { Foreground = { Color = '#bd93f9' } },
        { Text = 'Namn på nytt Workspace: ' },
      },
      action = wezterm.action_callback(function(window, pane, line)
        -- nil = Esc; tom rad ska inte skapa en namnlös workspace
        if line and line ~= '' then
          window:perform_action(act.SwitchToWorkspace { name = line }, pane)
        end
      end),
    },
  },
}

-- TUI-genvägar i ny tab — bara hemma: jobbdatorn har varken lazy-stacken eller k8s
if wezterm.hostname() == 'fedora' then
  for _, k in ipairs {
    { key = 'g', mods = 'ALT', action = act.SpawnCommandInNewTab { args = { 'lazygit' } } },
    { key = 'k', mods = 'ALT', action = act.SpawnCommandInNewTab { args = { home .. '/.local/bin/k9s' } } },
    { key = 's', mods = 'ALT', action = unless_fullscreen('s', 'ALT', act.SpawnCommandInNewTab { args = { home .. '/.local/bin/lazysql' } }) },
    { key = 'd', mods = 'ALT', action = act.SpawnCommandInNewTab { args = { home .. '/.local/bin/lazydocker' } } },
  } do
    table.insert(config.keys, k)
  end
end

-- =========================================================
-- TANGENTBORD: AltGr-fix för JUMP (svensk layout). Gäller inte hemdatorn.
-- =========================================================
-- AltGr ska ge tecknet ({[]}\|@ osv), inte Alt+tangent eller hopp till vänster.
-- Felsökning: sätt config.debug_key_events = true, tryck CTRL+SHIFT+L och en tangent för raw-koden.
-- Raw 113 är vänsterpilen på en vanlig Linux-tangentbordslayout, så bindningen hålls borta härifrån.
-- shortcut: undantar bara hemdatorn via värdnamn, byt till rätt raw-kod om debug_key_events visar AltGr på JUMP
if wezterm.hostname() ~= 'fedora' then
  config.use_dead_keys = false
  config.use_ime = false
  config.treat_left_ctrlalt_as_altgr = true
  config.send_composed_key_when_right_alt_is_pressed = true
  config.send_composed_key_when_left_alt_is_pressed = false
  -- Utökade tangentbordsprotokoll som fjärrsidan ofta inte förstår
  config.enable_csi_u_key_encoding = false
  config.enable_kitty_keyboard = false
  table.insert(config.keys, { key = 'raw:113', action = act.Nop })
end

-- =========================================================
-- STATUSRAD UPPE TILL HÖGER (SSH-varning + Workspace + Klocka)
-- =========================================================
wezterm.on('update-status', function(window, pane)
  local workspace = window:active_workspace()
  local time = wezterm.strftime('%H:%M')
  local proc = pane:get_foreground_process_name() or ''

  local elements = {}

  -- Röd varningsbricka om rutan är en aktiv SSH-session.
  -- Bara processen räknas: oh-my-zsh sätter titeln user@host:dir även lokalt.
  if proc:match('ssh') then
    table.insert(elements, { Background = { Color = '#ff0000' } })
    table.insert(elements, { Foreground = { Color = '#ffffff' } })
    table.insert(elements, { Attribute = { Intensity = 'Bold' } })
    table.insert(elements, { Text = ' ⚠️ SSH ' })
    table.insert(elements, 'ResetAttributes')
    table.insert(elements, { Background = { Color = '#000000' } })
  end

  -- Workspace (Dracula-lila)
  table.insert(elements, { Foreground = { Color = '#bd93f9' } })
  table.insert(elements, { Text = ' 🗂 ' .. workspace .. '  ' })

  -- Klocka (Dracula-grön)
  table.insert(elements, { Foreground = { Color = '#50fa7b' } })
  table.insert(elements, { Text = '🕒 ' .. time .. ' ' })

  window:set_right_status(wezterm.format(elements))
end)

-- =========================================================
-- SMARTA TAB-TITLAR (med emojis baserat på vad som körs)
-- =========================================================
wezterm.on('format-tab-title', function(tab, tabs, panes, config, hover, max_width)
  local pane = tab.active_pane
  local title = pane.title
  local index = tab.tab_index + 1

  -- Om det är en SSH session (processen, inte titeln, se update-status)
  if (pane.foreground_process_name or ''):match('ssh') then
    return '🌐 ' .. title
  end

  -- Om lazygit körs
  if title:match('lazygit') then
    return '🔀 ' .. index .. ': lazygit'
  end

  -- Om Helix körs (oh-my-zsh sätter titeln till kommandot, t.ex. "hx fil.md")
  if title:match('^hx') then
    return '📝 ' .. index .. ': ' .. title
  end

  -- Om kubectl eller k9s körs
  if title:match('kubectl') or title:match('k9s') then
    return '☸️ ' .. index .. ': ' .. title
  end

  -- Om ansible körs
  if title:match('ansible') then
    return '⚙️ ' .. index .. ': ' .. title
  end

  -- Om docker / lazydocker körs
  if title:match('docker') then
    return '🐳 ' .. index .. ': ' .. title
  end

  -- Om du läser loggar (tail, journalctl)
  if title:match('tail') or title:match('journalctl') then
    return '📄 ' .. index .. ': loggar'
  end

  -- Standard för vanlig terminal
  return '💻 ' .. index .. ': ' .. title
end)

return config

