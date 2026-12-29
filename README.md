![QuickFind](https://i.imgur.com/UjhgORC.png)

[![Discord Badge](https://img.shields.io/badge/Discord-5865F2?logo=discord&logoColor=fff&style=flat)](https://discord.gg/F8bhZUvQfz) [![GitHub Badge](https://img.shields.io/badge/GitHub-181717?logo=github&logoColor=fff&style=flat)](https://github.com/sragia/quickfind)

## **Quickly find actions you want to take**

Currently in very early development in terms of features, but main functionality is working.

![Addon In Action](https://i.imgur.com/WysNyYA.gif "Addon In Action")

### **What the hell is it? And why?**

Created from frustration of having to find dungeon portal in spellbook. Inspired by different IDE quick action functionality.

Esentially what this is, is a quick way to find some kind of action you want to take - Cast a spell, Use a toy or item, but don't want to put them on your action bars, this might help you.

## **Presets**

Currently there are some presets you can use to remove the need to adding everything yourself

Type `/qf` and switch them on or off in the sidebar.

QuickFind works on Retail and Forever. Presets for things that Forever does not have are not shown there.

#### Currently available presets

- **Mounts** - Shows all of your mounts that you have learned. At the moment, you need to reload/relog to show mounts that you have learned in the current session
- **Portals** - All portals to the dungeons/raids that are available (Retail), plus the mage teleports and portals, class and race teleports, hearthstones, toys and items that can teleport and that your character has. Items you have to wear are equipped by the first click and used by the second one. Currently there's 2 of the Siege of Boralus ones listed (horde/alliance) so just chose currect one or hide one you don't need. Maybe will fix it SoonTM
- **Bosses** - (Retail only) Pulls up boss in your Encounter Journal quickly
- **Interface Panels** - Allows you to open different interface windows quickly. Also works with all of your addons that have been added to Interface - Addons
- **Toys** - All of your learned toys

Preset entries can be changed or hidden individually too. Like mentioned for portals, you can hide a portal completely if you don't want to see it. Or if you want to change the name or add some more search words you can do that.

Hidden entries are listed under **Hidden** in the sidebar, where you can show one or all of them again. A preset entry you changed can be brought back with **Reset to Preset**.

### **How does this thing works?**

Press key combination - `Ctrl + P` (Changeable in Keybindings) and this will open up search input. Type anything in there and any suggestions that match your input will show up. From then on just press Enter to do the action of active suggestion or use arrow keys (or tab) to go between the results. Or just click with your mouse, whichever you prefer.

By default nothing will be here. Use previously mentioned Presets feature to add some or create your own.

![](https://i.imgur.com/JomCIfM.png)

To open the options type `/qf` or `/quickfind`, search for "settings" in QuickFind, or use the button in the game's Options under AddOns - QuickFind. One window holds your entries, the presets and the settings.

- **Adding** - Type a name to find your spells, items in your bags, toys and mounts, then press **Add**. A spell or item ID works too. You can also drag a spell, item or mount into the window.
- **Name** - What name you want to see when suggestion is shown
- **Search words** - Additional text that is being used for search. Maybe you don't want to start typing long name like Court of Stars, but just want to type "cos", add it here and it will find it
- **Icon** - Pick the icon shown next to the result
- **Write a Script** - Allows you to write some script that you want to be executed when this suggestion is activated. This currently is not executed in secure environment.

## **Styles**

You can choose between 6 styles currently of how your results will show up. You can switch between them in Settings

### Default

![](https://i.imgur.com/DPltaei.png)

### Compact

![](https://i.imgur.com/SVWMpsb.png)

### Modern

Matches the options window, with the logo's gradient under the search field and your matching letters in pink.

### Top Pick

The selected result is big, with a large icon, and the others are small around it.

### Spellbook

Parchment with gold icon frames and dark text.

### Delve Card

Brown leather with a bronze frame.

## API

Other addon developers can add their own results to QuickFind using `QuickFind:RegisterSource` API

Read how to use it [here](https://github.com/sragia/quickfind/wiki/API)
