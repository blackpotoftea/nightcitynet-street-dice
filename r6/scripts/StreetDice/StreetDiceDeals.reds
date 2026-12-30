// What Street Dice does with a newer NightCityNet, one that has `module NightCityNet.Deals`: "Roll dice" in the menu on
// a person, a yes/no card before V's eddies are at stake, and eddies the other player really wins and loses. With an
// older one the second half of this file stands in: no menu, no card, and only V's eddies move, as in 1.0.

// --- NightCityNet has them ---

@if(ModuleExists("NightCityNet.Deals"))
public func StreetDice_RegisterDeals() -> Void {
  StreetDice_SayRegistered("menu", NCN_Register(
      "{\"point\":\"menu\",\"version\":1,\"by\":\"potoftea.street-dice\",\"id\":\"roll_dice\","
    + "\"fields\":{\"label\":\"Roll dice\"},"
    + "\"functions\":{\"allowed\":\"StreetDice_MenuAllowed\",\"picked\":\"StreetDice_MenuPicked\"}}"));
  StreetDice_SayRegistered("card", NCN_Register(
      "{\"point\":\"ask\",\"version\":1,\"by\":\"potoftea.street-dice\",\"id\":\"stake\","
    + "\"functions\":{\"answered\":\"StreetDice_Answered\"}}"));
}

// The other player named the stake, so V is asked first. The roll starts in StreetDice_Answered. "" = asked.
@if(ModuleExists("NightCityNet.Deals"))
public func StreetDice_Agree(system: ref<StreetDiceSystem>, npcId: String, entityId: String, npcName: String, stake: Int32) -> String {
  let answer = NCN_AskV("{\"by\":\"potoftea.street-dice\",\"id\":\"stake\",\"npcId\":\"" + npcId
    + "\",\"text\":\"Roll dice for " + IntToString(stake) + " eddies?\",\"yes\":\"Roll\",\"data\":{\"entityId\":\"" + entityId
    + "\",\"name\":\"" + npcName + "\",\"stake\":" + IntToString(stake) + "}}");
  if !StrContains(answer, "\"ok\":true") {
    FTLog("[street-dice] V was not asked: " + answer);
    return "V cannot be asked right now";
  }
  system.SetAsking(true);
  return "";
}

@if(ModuleExists("NightCityNet.Deals"))
public func StreetDice_Answered(json: String) -> String {
  let system = StreetDice_System();
  if !IsDefined(system) {
    return "{\"ok\":false}";
  }
  system.SetAsking(false);
  let npcId = StreetDice_Str(json, "npcId");
  let npcName = StreetDice_Str(json, "name");
  let stake = StreetDice_Int(json, "stake");
  let answer = StreetDice_Str(json, "answer");
  if Equals(answer, "yes") {
    system.Start(npcId, StreetDice_Str(json, "entityId"), npcName, stake, 1.5);
  } else {
    // "dropped" is the game taking the card for something else: V said nothing, so nobody comments on it.
    if NotEquals(answer, "dropped") {
      system.TellDeclined(npcId, StreetDice_Str(json, "entityId"), npcName, stake);
    }
  }
  return "{\"ok\":true}";
}

// The menu's row, with the stakes V can pay.
@if(ModuleExists("NightCityNet.Deals"))
public func StreetDice_MenuAllowed(json: String) -> String {
  let allowed = StreetDice_Allowed(json);
  if !StrContains(allowed, "\"allowed\":true") {
    return allowed;
  }
  let stakes: array<Int32> = [10, 50, 100, 200, 500];
  let has = StreetDice_Eddies(GetGameInstance());
  let choices = "";
  let i = 0;
  while i < ArraySize(stakes) {
    if stakes[i] <= has {
      choices += (StrLen(choices) > 0 ? "," : "") + "{\"label\":\"" + IntToString(stakes[i]) + " eddies\",\"value\":"
        + IntToString(stakes[i]) + "}";
    }
    i += 1;
  }
  return "{\"allowed\":true,\"choices\":[" + choices + "]}";
}

// V picked a stake: that is the agreement, so there is no card.
@if(ModuleExists("NightCityNet.Deals"))
public func StreetDice_MenuPicked(json: String) -> String {
  let stake = StreetDice_Int(json, "value");
  let why = StreetDice_WhyNot(json, stake);
  if StrLen(why) > 0 {
    return why;
  }
  StreetDice_System().Start(StreetDice_Str(json, "npcId"), StreetDice_Str(json, "entityId"), StreetDice_Name(json), stake, 1.5);
  return "{\"ok\":true}";
}

@if(ModuleExists("NightCityNet.Deals"))
public func StreetDice_Pay(game: GameInstance, npcId: String, stake: Int32, vWon: Bool) -> Bool {
  let answer = NCN_MoveEddies("{\"by\":\"potoftea.street-dice\",\"from\":\"" + (vWon ? npcId : "V")
    + "\",\"to\":\"" + (vWon ? "V" : npcId) + "\",\"eddies\":" + IntToString(stake) + "}");
  if !StrContains(answer, "\"ok\":true") {
    FTLogError("[street-dice] " + IntToString(stake) + " eddies did not move, roll dropped: " + answer);
    return false;
  }
  return true;
}

// --- An older NightCityNet ---

@if(ModuleExists("NightCityNet") && !ModuleExists("NightCityNet.Deals"))
public func StreetDice_RegisterDeals() -> Void {}

@if(ModuleExists("NightCityNet") && !ModuleExists("NightCityNet.Deals"))
public func StreetDice_Agree(system: ref<StreetDiceSystem>, npcId: String, entityId: String, npcName: String, stake: Int32) -> String {
  // The dice land a moment later, so the person can finish saying "you're on".
  system.Start(npcId, entityId, npcName, stake, 4.0);
  return "";
}

@if(ModuleExists("NightCityNet") && !ModuleExists("NightCityNet.Deals"))
public func StreetDice_Pay(game: GameInstance, npcId: String, stake: Int32, vWon: Bool) -> Bool {
  let bank = GameInstance.GetTransactionSystem(game);
  let done = vWon ? bank.GiveItem(GetPlayer(game), MarketSystem.Money(), stake)
                  : bank.RemoveItem(GetPlayer(game), MarketSystem.Money(), stake);
  if !done {
    FTLogError("[street-dice] the game did not move V's " + IntToString(stake) + " eddies: roll dropped");
  }
  return done;
}
