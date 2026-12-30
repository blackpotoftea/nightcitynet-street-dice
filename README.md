# Street Dice

Roll dice for eddies with anybody in Night City you can talk to. An add-on for
[NightCityNet](https://github.com/blackpotoftea/NightcityNet-GamePlugin), for Cyberpunk 2077.

> **Needs a NightCityNet newer than 0.2.13.** The feature it uses is not in a release yet. With an older one
> the mod does nothing, and nobody offers to roll.

## How to play

Stand in front of somebody and ask: *"Roll you for a hundred eddies?"* They decide for themselves whether they play, and may
haggle over the stake or say no.

1. Agree on a stake, from 10 to 500 eddies.
2. A few seconds later the dice land: two each, the higher total wins. The screen shows both rolls.
3. The stake is paid to V, or taken from V. A tie moves nothing.
4. They say something about it, and everybody who saw it remembers it.

You cannot play on the phone, in a fight, during a quest scene, with Johnny, or for more than V has.

## Install

You need NightCityNet and everything it needs. Then install the zip from
[Releases](https://github.com/blackpotoftea/nightcitynet-street-dice/releases) with Mod Organizer 2 or Vortex, or unpack it
into the game's folder. Restart the game.

To remove it, delete `r6\scripts\StreetDice` and `r6\nightcitynet\external\potoftea.street-dice`.

## If nobody rolls

- In NightCityNet's control panel, open **Debug → Mod options**: `Roll Dice` should be in the list, with its last failure.
- On a person's **Actions** tab you can switch `Roll Dice` off or give it a cooldown. Check that it is on.

## For modders

This is also an example of a mod that adds to NightCityNet with code. All of it is two files:

| File | Shows |
|---|---|
| [`StreetDice.reds`](r6/scripts/StreetDice/StreetDice.reds) | An action with a parameter (`NCN_Register`), and an event of its own (`NCN_EventLater`). It compiles without NightCityNet too |
| [`street_dice_rolled.yaml`](r6/nightcitynet/external/potoftea.street-dice/triggers/street_dice_rolled.yaml) | A reaction to that event: what the other player is told, so that they answer in their own words |

## License

MIT, see [LICENSE](LICENSE). Not affiliated with CD PROJEKT RED.
