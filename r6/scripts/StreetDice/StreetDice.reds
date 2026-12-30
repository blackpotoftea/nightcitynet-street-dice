// Street Dice: people in Night City can roll dice against V for eddies. Needs NightCityNet; without it nothing here
// is compiled. NightCityNet offers "Roll Dice" to the person V talks to, checks the stake is a number, and calls us.

@if(ModuleExists("NightCityNet"))
public class StreetDiceSystem extends ScriptableSystem {
  private let m_rolling: Bool;

  // Every save load: registering the same entry again replaces it.
  private func OnAttach() -> Void {
    this.m_rolling = false;
    let answer = NCN_Register(
        "{\"point\":\"action\",\"version\":1,\"by\":\"potoftea.street-dice\",\"id\":\"roll_dice\","
      + "\"fields\":{\"name\":\"Roll Dice\","
      + "\"description\":\"you roll dice against V for eddies, only once you both agreed on the stake. The dice decide, so never say who won.\","
      + "\"params\":[{\"name\":\"stake\",\"type\":\"int\",\"description\":\"eddies each, 10 to 500\"}],"
      + "\"needsBody\":true,"
      + "\"offer\":{\"all\":[{\"not\":{\"quest_scene\":true}},{\"not\":{\"in_combat\":true}}]}},"
      + "\"functions\":{\"allowed\":\"StreetDice_Allowed\",\"run\":\"StreetDice_Run\"}}");
    if StrContains(answer, "\"ok\":true") {
      FTLog("[street-dice] registered");
    } else {
      FTLogError("[street-dice] refused: " + answer);
    }
  }

  public final func IsRolling() -> Bool {
    return this.m_rolling;
  }

  // The dice land a moment later, so the person can finish saying "you're on".
  public final func Start(npcId: String, entityId: String, npcName: String, stake: Int32) -> Void {
    let roll = new StreetDiceRoll();
    roll.system = this;
    roll.npcId = npcId;
    roll.entityId = entityId;
    roll.npcName = npcName;
    roll.stake = stake;
    this.m_rolling = true;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(roll, 4.0, true);
  }

  public final func Finish(npcId: String, entityId: String, npcName: String, stake: Int32) -> Void {
    this.m_rolling = false;
    // V may have spent it since the stake was agreed.
    if StreetDice_Eddies(this.GetGameInstance()) < stake {
      this.Show("Dice: you no longer have " + IntToString(stake) + " eddies. No roll.");
      return;
    }
    let vRoll = RandRange(1, 7) + RandRange(1, 7);
    let npcRoll = RandRange(1, 7) + RandRange(1, 7);
    let outcome = "tie";
    let result = "Nobody won";
    let shown = "a tie, nobody pays";
    let player = GetPlayer(this.GetGameInstance());
    let bank = GameInstance.GetTransactionSystem(this.GetGameInstance());
    if vRoll > npcRoll {
      if !bank.GiveItem(player, MarketSystem.Money(), stake) {
        FTLogError("[street-dice] the game did not give V " + IntToString(stake) + " eddies: roll dropped");
        return;
      }
      outcome = "v_won";
      result = "V won " + IntToString(stake) + " eddies";
      shown = "you win " + IntToString(stake) + " eddies";
    }
    if vRoll < npcRoll {
      if !bank.RemoveItem(player, MarketSystem.Money(), stake) {
        FTLogError("[street-dice] the game did not take V's " + IntToString(stake) + " eddies: roll dropped");
        return;
      }
      outcome = "npc_won";
      result = npcName + " won " + IntToString(stake) + " eddies";
      shown = "you lose " + IntToString(stake) + " eddies";
    }
    this.Show("Dice: you " + IntToString(vRoll) + ", " + npcName + " " + IntToString(npcRoll) + ": " + shown + ".");

    // What everybody who saw it remembers; street_dice_rolled.yaml has the person answer it.
    let msg = "V and " + npcName + " rolled dice for " + IntToString(stake) + " eddies. V rolled " + IntToString(vRoll)
      + ", " + npcName + " rolled " + IntToString(npcRoll) + ". " + result + ".";
    let queued = NCN_EventLater("{\"type\":\"potoftea.dice.rolled\",\"payload\":{\"msg\":\"" + msg
      + "\",\"originator\":\"" + npcId + "\",\"originatorEid\":\"" + entityId
      + "\",\"outcome\":\"" + outcome + "\",\"stake\":" + IntToString(stake)
      + ",\"vRoll\":" + IntToString(vRoll) + ",\"npcRoll\":" + IntToString(npcRoll) + "}}");
    FTLog("[street-dice] " + msg + (queued ? "" : " (NightCityNet did not take the event)"));
  }

  private final func Show(text: String) -> Void {
    let message: SimpleScreenMessage;
    message.isShown = true;
    message.duration = 5.0;
    message.message = text;
    message.isInstant = true;
    GameInstance.GetBlackboardSystem(this.GetGameInstance()).Get(GetAllBlackboardDefs().UI_Notifications)
      .SetVariant(GetAllBlackboardDefs().UI_Notifications.OnscreenMessage, ToVariant(message), true);
  }
}

@if(ModuleExists("NightCityNet"))
public class StreetDiceRoll extends DelayCallback {
  public let system: wref<StreetDiceSystem>;
  public let npcId: String;
  public let entityId: String;
  public let npcName: String;
  public let stake: Int32;

  public func Call() -> Void {
    if IsDefined(this.system) {
      this.system.Finish(this.npcId, this.entityId, this.npcName, this.stake);
    }
  }
}

@if(ModuleExists("NightCityNet"))
public func StreetDice_Eddies(game: GameInstance) -> Int32 {
  return GameInstance.GetTransactionSystem(game).GetItemQuantity(GetPlayer(game), MarketSystem.Money());
}

@if(ModuleExists("NightCityNet"))
public func StreetDice_System() -> ref<StreetDiceSystem> {
  return GameInstance.GetScriptableSystemsContainer(GetGameInstance()).Get(n"StreetDiceSystem") as StreetDiceSystem;
}

// The text of "key":"..." in `json`, "" when it is not there. Enough for the flat values read here.
@if(ModuleExists("NightCityNet"))
public func StreetDice_Str(json: String, key: String) -> String {
  let start = "\"" + key + "\":\"";
  if !StrContains(json, start) {
    return "";
  }
  return StrBeforeFirst(StrAfterFirst(json, start), "\"");
}

// The whole number after "key": in `json`, 0 when it is not there.
@if(ModuleExists("NightCityNet"))
public func StreetDice_Int(json: String, key: String) -> Int32 {
  let start = "\"" + key + "\":";
  if !StrContains(json, start) {
    return 0;
  }
  let rest = StrBeforeFirst(StrAfterFirst(json, start) + ",", ",");
  return StringToInt(StrBeforeFirst(rest + "}", "}"), 0);
}

// Asked once per turn: may this person be offered Roll Dice now?
@if(ModuleExists("NightCityNet"))
public func StreetDice_Allowed(json: String) -> String {
  if StrLen(StreetDice_Str(json, "entityId")) == 0 {
    return "{\"allowed\":false,\"why\":\"not here in person\"}";
  }
  // Only V can see Johnny: no dice, and no pockets.
  if Equals(StreetDice_Str(json, "npcId"), "johnny") {
    return "{\"allowed\":false,\"why\":\"Johnny cannot hold dice\"}";
  }
  let system = StreetDice_System();
  if !IsDefined(system) || system.IsRolling() {
    return "{\"allowed\":false,\"why\":\"a roll is still going\"}";
  }
  if StreetDice_Eddies(GetGameInstance()) < 10 {
    return "{\"allowed\":false,\"why\":\"V has under 10 eddies\"}";
  }
  return "{\"allowed\":true}";
}

// Asked when the person picked Roll Dice. ok = the dice are rolling, not who won.
@if(ModuleExists("NightCityNet"))
public func StreetDice_Run(json: String) -> String {
  let entityId = StreetDice_Str(json, "entityId");
  if StrLen(entityId) == 0 {
    return "{\"ok\":false,\"code\":\"not_here\",\"why\":\"not here in person\"}";
  }
  let stake = StreetDice_Int(json, "stake");
  if stake < 10 || stake > 500 {
    return "{\"ok\":false,\"code\":\"not_allowed\",\"why\":\"the stake is 10 to 500 eddies\"}";
  }
  if StreetDice_Eddies(GetGameInstance()) < stake {
    return "{\"ok\":false,\"code\":\"not_allowed\",\"why\":\"V does not have that many eddies\"}";
  }
  let system = StreetDice_System();
  if !IsDefined(system) || system.IsRolling() {
    return "{\"ok\":false,\"code\":\"busy\",\"why\":\"a roll is still going\"}";
  }
  // The name goes into our own JSON: one with an escaped character in it would break that.
  let npcName = StreetDice_Str(json, "name");
  if StrLen(npcName) == 0 || StrContains(npcName, "\\") {
    npcName = "the other player";
  }
  system.Start(StreetDice_Str(json, "npcId"), entityId, npcName, stake);
  return "{\"ok\":true}";
}
