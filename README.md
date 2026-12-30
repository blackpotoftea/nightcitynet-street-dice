# Street Dice

Roll dice for eddies with anybody in Night City you can talk to. An add-on for
[NightCityNet](https://github.com/blackpotoftea/NightcityNet-GamePlugin), for Cyberpunk 2077.

> **Needs NightCityNet 0.2.14 or newer.** The menu, the yes/no card and the other player's own eddies need a version newer than
> 0.2.14. On 0.2.14 you start a roll by talking.

## How to play

**From the menu:** look at somebody close by, press interact, pick **Roll dice**, then pick a stake.

**By talking:** ask *"Roll you for a hundred eddies?"* They decide for themselves whether they play, and may haggle or say no.
When they agree, a card asks you to confirm the stake.

1. The stake is 10 to 500 eddies, and never more than you have.
2. The dice land: two each, the higher total wins. The screen shows both rolls.
3. The loser pays the winner. A tie moves nothing.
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

This is also an example of a mod that adds to NightCityNet with code. All of it is four files:

| File | Shows |
|---|---|
| [`StreetDice.reds`](r6/scripts/StreetDice/StreetDice.reds) | An action with a parameter (`NCN_Register`), and an event of its own (`NCN_EventLater`). It compiles without NightCityNet too |
| [`StreetDiceDeals.reds`](r6/scripts/StreetDice/StreetDiceDeals.reds) | A row in the menu on a person, a yes/no question to V (`NCN_AskV`), and eddies that change hands (`NCN_MoveEddies`), each with a stand-in for an older NightCityNet |
| [`street_dice_rolled.yaml`](r6/nightcitynet/external/potoftea.street-dice/triggers/street_dice_rolled.yaml), [`street_dice_declined.yaml`](r6/nightcitynet/external/potoftea.street-dice/triggers/street_dice_declined.yaml) | Reactions to those events: what the other player is told, so that they answer in their own words |

## License

MIT, see [LICENSE](LICENSE). Not affiliated with CD PROJEKT RED.
