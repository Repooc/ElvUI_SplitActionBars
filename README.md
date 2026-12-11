# Split ActionBars *(ElvUI Plugin)*

Add a custom gap to your ElvUI action bars. Choose the button where the split begins and adjust the spacing to leave room for trackers, class resources, or other UI elements.

Split ActionBars works with ElvUI's numbered player action bars and keeps ElvUI's paging and key bindings. Each bar has its own split settings, saved with your ElvUI profile.

## Features

- Choose the button that starts the second section of each bar.
- Place the split halfway through the displayed buttons with one click.
- Adjust the gap independently of normal button spacing.
- Use zero spacing for no gap or negative spacing to overlap buttons.
- Split horizontal, vertical, and multi-row layouts using ElvUI's growth direction.
- See a notice when your chosen split button is outside the bar's displayed button count.
- Reset a bar's split settings independently of its other action bar settings.

## Setup

Requires ElvUI 16.04 or later for your WoW client. Designed for Retail and Classic clients supported by ElvUI, including Wrath (Titan Reforged).

1. Open ElvUI settings with `/ec` and go to **Repooc Reforged Plugins > Split ActionBars > Player Bars**.
2. Select the bar you want to split.
3. Enable the split and choose **Split Before Button**.
4. Adjust **Split Spacing** to set the gap before that button.

The same controls are available under **ActionBars > Player Bars > a bar > Split ActionBars**. Use **Split in Half** to choose the midpoint for the current button count; odd counts put the extra button in the second section. Use **Reset Split Settings** to restore that bar's split defaults. Setup information and support links are available under **Repooc Reforged Plugins > Split ActionBars > Help**.

Split Spacing replaces normal button spacing at the selected button. At the start of a row, the gap is vertical; elsewhere, it is horizontal. If you reduce the bar's button count below the split button, the setting is kept for when that button is displayed again.

## Translations

Each language file in `ElvUI_SplitActionBars/Locales` lists every plugin-specific string. Replace `true` with a quoted translation, leaving the English key unchanged. Untranslated entries display their English key. Keep the `%s` placeholder in the ElvUI version requirement message.

English (`enUS`) also provides the fallback for `enGB`. Shared labels such as Enable, Help, and Player Bars use ElvUI's translations and are listed as comments for reference.

## Download and support

[Wago AddOns](https://addons.wago.io/addons/split-actionbars-elvui-plugin) | [CurseForge](https://www.curseforge.com/wow/addons/split-actionbars-elvui-plugin) | [Discord](https://repoocreforged.dev/discord)

Credit to dlecina for the original idea and some of the logic.
