-- Ported from pre-4.0 input.conf.
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input

hl.config({
  input = {
    -- Burmese lives in Fcitx5 (keyboard-mm), switched with SUPER + I.
    -- Keep it out of kb_layout: a second xkb layout adds a dead step to the
    -- SUPER + I cycle, so reaching Burmese would take two presses.
    kb_layout = "us",
    kb_options = "compose:caps",

    -- Change speed of keyboard repeat.
    repeat_rate = 40,
    repeat_delay = 600,

    -- Start with numlock on by default.
    numlock_by_default = true,

    touchpad = {
      -- Control the speed of your scrolling.
      scroll_factor = 0.4,
    },
  },
})

-- Scroll nicely in the terminal.
o.window("(Alacritty|kitty)", { scroll_touchpad = 1.5 })
o.window("com.mitchellh.ghostty", { scroll_touchpad = 0.2 })