# Rowsfire B107 V2 for the FlightFactor 777 v2

[![Latest release](https://img.shields.io/github/v/release/jeffsasha/rowsfire-b107-ff777v2?label=release&color=brightgreen)](https://github.com/jeffsasha/rowsfire-b107-ff777v2/releases/latest)
[![Status: active](https://img.shields.io/badge/status-active-brightgreen)](CHANGELOG.md)
[![X-Plane 12 on Windows](https://img.shields.io/badge/X--Plane%2012-Windows-blue)](#what-you-need)
[![Aircraft: 777-200ER, 777-300ER and 777F](https://img.shields.io/badge/FF777%20v2-200ER%20%7C%20300ER%20%7C%20777F-blue)](#downloads)
[![Hardware test: not recorded](https://img.shields.io/badge/hardware%20test-not%20recorded-orange)](#test-status)
[![License: MIT](https://img.shields.io/github/license/jeffsasha/rowsfire-b107-ff777v2?label=license&color=blue)](LICENSE)

Use a Rowsfire B107 V2 overhead panel with the FlightFactor 777 v2 in X-Plane 12.

The B107 V2 is a physical overhead panel modeled on the Boeing 737. This community project makes its switches and knobs operate matching controls in the 777, such as fuel pumps, hydraulics, PACKs and lights. Where the two aircraft differ, a B107 control is assigned to a useful 777 function instead.

This is not an official Rowsfire or FlightFactor product.

## How it works

![Diagram: moving a B107 switch sends a signal to Rowsfire App, which looks it up in the aircraft's JSON profile. Most controls then go through the shared Lua script to the FF777; some go to the FF777 directly.](docs/images/how-it-works.png)

You install two files:

- **A Rowsfire profile (JSON).** It tells Rowsfire App what each B107 control should do. Each aircraft has its own profile.
- **A FlyWithLua script (Lua).** It handles controls that need extra logic. For most switches, it checks the cockpit position first, so moving a B107 switch to ON does not turn off something that is already on. All three aircraft share this one file.

## What you need

- X-Plane 12 on Windows
- FlightFactor 777 v2: 777-200ER, 777-300ER or 777F
- Rowsfire B107 V2
- [Rowsfire App](https://rowsfire.com/pages/rowsfireapp). This project was developed with version **3.3.0.0**, the release that added custom event mapping.
- [FlyWithLua NG+](https://github.com/X-Friese/FlyWithLua) for X-Plane 12

## Downloads

Download the profile for your aircraft **and** the shared script.

| Aircraft | X-Plane aircraft ID | Rowsfire profile |
|---|---|---|
| 777-200ER | `777-200ER_xp12` | [B107_V2_FF777-200ER_v0.7.7.json](https://github.com/jeffsasha/rowsfire-b107-ff777v2/releases/download/v0.7.7/B107_V2_FF777-200ER_v0.7.7.json) |
| 777-300ER | `777-300ER_xp12` | [B107_V2_FF777-300ER_v0.7.6_GLARESHIELD_ONLY.json](https://github.com/jeffsasha/rowsfire-b107-ff777v2/releases/download/v0.7.7/B107_V2_FF777-300ER_v0.7.6_GLARESHIELD_ONLY.json) |
| 777F | `777-F_xp12` | [B107_V2_FF777F_v0.7.7.json](https://github.com/jeffsasha/rowsfire-b107-ff777v2/releases/download/v0.7.7/B107_V2_FF777F_v0.7.7.json) |

| Used by | Shared FlyWithLua script |
|---|---|
| All three aircraft | [B107_FF777_v0.7.7_Multi_Aircraft.lua](https://github.com/jeffsasha/rowsfire-b107-ff777v2/releases/download/v0.7.7/B107_FF777_v0.7.7_Multi_Aircraft.lua) |

The version numbers for the 777-300ER are meant to differ: it uses its v0.7.6 profile with the v0.7.7 script. Despite `GLARESHIELD_ONLY` in its name, that file is the complete profile, with the same 46 mappings as the other two.

## Installation

### Part 1: Install the script

1. Close X-Plane.
2. Open this folder inside your X-Plane 12 installation:

   ```text
   X-Plane 12/Resources/plugins/FlyWithLua/Scripts
   ```

3. Look for older B107/FF777 scripts from this project. Create a backup folder somewhere outside the `FlyWithLua` folder, such as in Documents, and **move** the old scripts there. Leave your other scripts alone.
4. Copy `B107_FF777_v0.7.7_Multi_Aircraft.lua` into `Scripts`.

   ![Diagram of the FlyWithLua folder with three callouts: 1, open the Scripts folder; 2, copy the shared script here; 3, move older B107 FF777 scripts out.](docs/images/scripts-folder.png)

   *1: the Scripts folder. 2: the new shared script. 3: an older script that must be moved out.*

5. Start X-Plane. If it was already running, choose **Reload all Lua script files** from the FlyWithLua menu under Plugins, or restart X-Plane.

### Part 2: Import the profile

1. In X-Plane, load the 777 you want to fly and wait for the cockpit to finish loading.
2. Open Rowsfire App and connect the B107 V2.
3. In the aircraft dropdown, select the same aircraft. The 777-200ER, for example, can appear as `Boeing 777-200ER (in the simulator · new)`.
4. Import the JSON for that aircraft using the app's custom mapping import. Check that the aircraft ID in the file matches the one in the download table.
5. Repeat these steps for each 777 variant you fly. You do not need to install the Lua script again.

> **Screenshot needed:** Rowsfire App 3.3.0.0 with the aircraft dropdown open on `Boeing 777-200ER (in the simulator · new)` and the import button visible. The exact name of the import button has not been confirmed, so this guide does not quote it.

## Quick test

Do this while parked, with the engines off.

1. **Battery:** move the B107 battery switch OFF, then ON. The cockpit switch should follow.
2. **One exterior light:** with power available, move LOGO or TAXI on and off.
3. **The Lua script:** use the mouse to turn the logo light ON in the cockpit while the B107 LOGO switch is OFF. Now move the B107 switch to ON. The cockpit switch should **stay ON**. The script saw that no change was needed.
4. **A control that does not use Lua:** turn LAND ALT. The glareshield panel lighting should change. If this works but the battery and logo light do not, the problem is the script. If nothing works, check the Rowsfire connection and profile.
5. **Aircraft change:** load another 777 variant whose profile you have imported. Check that Rowsfire now shows that aircraft, then repeat step 1.

B107 switches are not applied when you connect, so the cockpit may not match the panel at first. Move a switch away and back to bring it into line.

## What each control does

![Diagram listing the mapped B107 controls in eight numbered groups: electrical and APU, fuel, hydraulic pumps, air, ice protection, exterior lights, cabin and interior, and rotary knobs.](docs/images/b107-control-groups.png)

*The eight groups match the sections below. This diagram does not show physical positions on the panel.*

> **Photo needed:** a straight-on photo of the whole B107 V2, to mark these groups on the real panel.

### Controls people ask about most

![Diagram pairing nine B107 controls with their FF777 functions, including ELEC 2 to C1 ELEC, C1 AIR and L ELEC, PANEL BRIGHT to MASTER BRIGHT, and LAND ALT to glareshield panel lighting.](docs/images/b107-to-ff777.png)

*These nine work differently from what the B107 label or the 737 layout suggests. All of them are explained below.*

"Lua" shows whether a control needs the shared script.

### 1. Electrical and APU

| B107 control | FF777 function | Lua |
|---|---|---|
| Battery | Battery | Yes |
| Ground power ON or OFF | Presses **both** the primary and secondary external power buttons. Either B107 position sends the same press, so it toggles the current state. | No |
| APU GEN 1 (left) ON / OFF | APU generator. Experimental. | Yes |
| APU selector | OFF / ON / START | No |

### 2. Fuel

| B107 control | FF777 function | Lua |
|---|---|---|
| Left FWD, left AFT | Left forward and aft pumps | Yes |
| Right FWD, right AFT | Right forward and aft pumps | Yes |
| Center L, center R | Center left and right pumps | Yes |
| Crossfeed | Forward crossfeed. Experimental. | Yes |

### 3. Hydraulic pumps

| B107 control | FF777 function | Lua |
|---|---|---|
| **ENG 1** | Left engine primary pump | Yes |
| **ELEC 2** | C1 ELEC, C1 AIR and L ELEC together | Yes |
| **ELEC 1** | C2 ELEC, C2 AIR and R ELEC together | Yes |
| **ENG 2** | Right engine primary pump | Yes |

Note the numbering: ELEC **2** operates the C**1** group, and ELEC **1** operates the C**2** group. ON sends the AIR and L/R ELEC selectors to position 1, and OFF sends them to position 0.

### 4. Air

| B107 control | FF777 function | Lua |
|---|---|---|
| **L PACK, R PACK** | OFF turns the PACK off. AUTO and HIGH both select AUTO. | Yes |
| Engine 1, APU and engine 2 bleed | Left engine, APU and right engine bleed | Yes |
| L RECIRC FAN | Upper recirculation fans | Yes |
| R RECIRC FAN | Lower recirculation fans | Yes |
| Trim air | Left and right trim air together | Yes |

### 5. Ice protection

| B107 control | FF777 function | Lua |
|---|---|---|
| Window heat, all four switches | Left side, left forward, right forward and right side window heat | Yes |
| Wing anti-ice | OFF / AUTO | No |
| Engine 1 and 2 anti-ice | Left and right engine anti-ice, OFF / AUTO | No |

### 6. Exterior lights

| B107 control | FF777 function | Lua |
|---|---|---|
| **LANDING L** | Left **and nose** landing lights | Yes |
| **LANDING R** | Right landing light | Yes |
| Runway turnoff L, R | Left and right runway turnoff lights | Yes |
| Taxi, logo, wing | Matching light | Yes |
| ANTI COLLISION | Beacon | Yes |
| POSITION | Strobe: on in STROBE & STEADY, off in the other two positions | Yes |

### 7. Cabin and interior

| B107 control | FF777 function | Lua |
|---|---|---|
| Cabin utility | Cabin/utility and passenger seat power buttons together | Yes |
| Emergency exit lights | OFF / ARMED / ON | No |
| Dome light | BRIGHT turns storm lighting off and raises the dome light one step. The middle position turns storm lighting on. DIM turns storm lighting off and lowers the dome light one step. | Yes |
| **GRD CALL** | Pushes the MASTER BRIGHT knob | No |

### 8. Rotary knobs

| B107 control | FF777 function | Lua |
|---|---|---|
| **PANEL BRIGHT** | Turns the MASTER BRIGHT knob | Yes |
| **FLT ALT** | Overhead panel and circuit breaker panel lighting together | No |
| **LAND ALT** | Glareshield panel lighting | No |

PANEL BRIGHT moves the cockpit knob by the amount you turn it. After loading an aircraft or reloading scripts, the first position it sends is only a starting reference, unless the knob is at either end. Turn it fully to one end to line the two up. The script continues to the end stop over a few seconds.

B107 controls not listed here are not mapped by this project. The profiles also do not drive any B107 indicator lights.

## Troubleshooting

**The wrong aircraft profile is active**

- Compare the aircraft loaded in X-Plane with the one selected in Rowsfire. The 200ER, 300ER and 777F are separate entries.
- Import the JSON whose ID matches the aircraft: `777-200ER_xp12`, `777-300ER_xp12` or `777-F_xp12`. Renaming a JSON file does not change the aircraft it is for.
- The script only works when the aircraft file is named `777-200ER_xp12.acf`, `777-300ER_xp12.acf` or `777-F_xp12.acf`.

**An older script is still installed**

- Signs include a switch that moves and jumps back, or behavior that does not match the tables above. Two scripts may be answering the same command.
- Move every older B107/FF777 script out of `Scripts`, leave only `B107_FF777_v0.7.7_Multi_Aircraft.lua`, and restart X-Plane.

**The profile imports but nothing responds**

1. Turn LAND ALT, which does not use Lua.
2. If LAND ALT also does nothing, check that Rowsfire is connected to the panel and to X-Plane, and that the right aircraft is selected. Rowsfire's X-Plane connection uses a bridge; its release notes describe clicking **Install Bridge** in the app before starting the simulator.
3. If LAND ALT works but the battery does not, check that the script is in `Scripts`. Then look in `FlyWithLua/Scripts (Quarantine)`, where FlyWithLua moves scripts that fail to load.
4. Open `Log.txt` in the main X-Plane folder and search for `[B107 FF777]`. The script writes a message there when it skips a control because the cockpit switch is missing or still moving.

**Only one control is wrong**

Move it away and back once, then check its row in the tables. If it is still wrong, open an issue with the aircraft, control name, Rowsfire App version and any `[B107 FF777]` lines. Remove personal details from logs before posting them.

## Going back to your old setup

1. Close X-Plane.
2. Remove `B107_FF777_v0.7.7_Multi_Aircraft.lua` from `Scripts`.
3. Move your old script back from the backup folder. Skip this if you did not have one.
4. In Rowsfire, select the 777 variant and re-import your previous profile, or stop using the custom one for that aircraft.
5. Start X-Plane and repeat the battery test.

### Keeping your Zibo profiles

These profiles are labeled for the 777 aircraft IDs only, and the script does nothing unless one of the three 777s is loaded. Your Zibo 737 setup can stay in place.

Before each import, check that the Rowsfire dropdown shows a 777 and not the Zibo. Keep your own copies of any custom Zibo JSON files. After installing, load the Zibo and test a few switches.

## Test status

| Aircraft | Checked against the files | Tested with a physical B107 V2 |
|---|---|---|
| 777-200ER | Yes | No test recorded |
| 777-300ER | Yes | No test recorded |
| 777F | Yes | No test recorded |

"Checked against the files" means that the JSON is valid, the aircraft ID is correct, and every script command named in the profile exists in the Lua script. The script was also run against a simple stand-in for X-Plane. For all three aircraft names, its ON/OFF commands reached the requested position, and repeating a command did not toggle the switch back.

Those checks do not prove that a control works in the real FF777. The following most need a hardware test:

- PACK switches. In the profiles, position 0 matches UP on the other three-position switches, but on the PACK switches it does not (0 is AUTO, UP is OFF). Confirm that OFF, AUTO and HIGH each do what the table says.
- APU GEN and crossfeed, which the profiles mark as experimental, and the beacon, marked as a candidate.
- Ground power, emergency exit lights, and the ELEC 1 and ELEC 2 pump groups.
- PANEL BRIGHT across its full range.

## License

Released under the [MIT License](LICENSE).

Rowsfire, FlightFactor, Boeing and X-Plane are trademarks of their respective owners.
