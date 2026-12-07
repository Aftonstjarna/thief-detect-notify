// Detection Notification mod (detect_notify.kpf)
// Standalone notification overlay that watches:
// 1. DrAchDetected (and optionally per-AI Creature detections via detect_notify_repeat) for [DETECTED] alerts
// 2. Hostile AI searching / combat status changes for brief [CAUTION] and [DANGER] notifications

if ("g_DetectNotifyOverlay" in getroottable() && g_DetectNotifyOverlay != null) {
	try {
		DarkOverlay.RemoveHandler(g_DetectNotifyOverlay);
	} catch (e) {
	}
	g_DetectNotifyOverlay = null;
}

g_DetectNotifyState <- {
	initialized = false,
	wasDetected = false,
	lastSimTime = -1,
	lastPlayer = 0,
	aiDetected = {},
	aiClearedAt = {},
	lastStatus = 0,
	lastStatusCheck = -1,
	pendingLowerStatus = -1,
	pendingLowerSince = -1,
	lastDetectMsgTime = -10000
};

class DetectNotifyOverlay extends IDarkOverlayHandler {
	function GetConfigInt(name, defaultVal) {
		if (Engine.ConfigIsDefined(name)) {
			local v = int_ref();
			Engine.ConfigGetInt(name, v);
			return v.tointeger();
		}
		return defaultVal;
	}

	function HasMetaPropSafe(obj, name) {
		local mp = Object.Named(name);
		if (mp == 0) {
			return false;
		}
		return Object.HasMetaProperty(obj, mp);
	}

	function DescribeObj(obj) {
		if (obj <= 0 || !Object.Exists(obj)) {
			return "obj(" + obj + ")";
		}
		local name = Object.GetName(obj);
		if (name == null || name == "") {
			local arch = Object.Archetype(obj);
			if (arch != 0) {
				name = Object.GetName(arch);
			}
		}
		if (name == null || name == "") {
			name = "obj";
		}
		return name + " (" + obj + ")";
	}

	function IsActiveHostileAI(ai, player) {
		if (ai <= 0 || ai == player || !Object.Exists(ai)) {
			return false;
		}
		if (HasMetaPropSafe(ai, "M-KnockedOut") || HasMetaPropSafe(ai, "M-AI-Stasis")) {
			return false;
		}
		if (Property.Possessed(ai, "AI_Mode")) {
			local mode = Property.Get(ai, "AI_Mode");
			// 0 = Asleep, 5 = Dead
			if (mode == 0 || mode == 5) {
				return false;
			}
		}
		if (Property.Possessed(ai, "HitPoints") && Property.Get(ai, "HitPoints") <= 0) {
			return false;
		}
		if (Property.Possessed(ai, "AI_Team")) {
			// 0 = Good (player team), 1 = Neutral
			if (Property.Get(ai, "AI_Team") <= 1) {
				return false;
			}
		}
		if (Property.Possessed(ai, "NoStatDetect") && Property.Get(ai, "NoStatDetect")) {
			return false;
		}
		return true;
	}

	function IsLivingRivalAI(ai, dest, player) {
		if (dest == player || dest <= 0 || !Object.Exists(dest)) {
			return false;
		}
		if (!Property.Possessed(dest, "AI_Team")) {
			return false;
		}
		local aiTeam = Property.Possessed(ai, "AI_Team") ? Property.Get(ai, "AI_Team") : 2;
		local destTeam = Property.Get(dest, "AI_Team");
		if (destTeam <= 1 || destTeam == aiTeam) {
			return false;
		}
		if (HasMetaPropSafe(dest, "M-KnockedOut")) {
			return false;
		}
		if (Property.Possessed(dest, "AI_Mode") && Property.Get(dest, "AI_Mode") == 5) {
			return false;
		}
		return true;
	}

	function HasExclusiveOtherAttack(ai, player) {
		local hasPlayerAttack = false;
		local hasOtherAttack = false;
		foreach (l in Link.GetAll("AIAttack", ai, 0)) {
			if (sLink(l).dest == player) {
				hasPlayerAttack = true;
			} else {
				hasOtherAttack = true;
			}
		}
		return (hasOtherAttack && !hasPlayerAttack);
	}

	function GetCurrentDetectors(player) {
		local detectors = {};
		foreach (l in Link.GetAll("AIAwareness", 0, player)) {
			local ai = sLink(l).source;
			if (ai <= 0 || ai == player || !Object.Exists(ai)) {
				continue;
			}
			if (!Object.InheritsFrom(ai, "Creature")) {
				continue;
			}
			if (Property.Possessed(ai, "NoStatDetect") && Property.Get(ai, "NoStatDetect")) {
				continue;
			}
			if (HasMetaPropSafe(ai, "M-KnockedOut") || HasMetaPropSafe(ai, "M-AI-Stasis")) {
				continue;
			}
			if (Property.Possessed(ai, "AI_Mode") && Property.Get(ai, "AI_Mode") == 5) {
				continue;
			}
			if (Property.Possessed(ai, "HitPoints") && Property.Get(ai, "HitPoints") <= 0) {
				continue;
			}
			local linkLvl = LinkTools.LinkGetData(l, "Level");
			if (linkLvl < 3) {
				continue;
			}
			if (AI.GetAlertLevel(ai) < 3) {
				continue;
			}
			detectors[ai] <- true;
		}
		return detectors;
	}

	function EvaluateStatus(player, cautionAlertLvl) {
		local status = 0;
		local maxSearchAlert = 0;

		foreach (l in Link.GetAll("AIAttack", 0, player)) {
			local src = sLink(l).source;
			if (IsActiveHostileAI(src, player)) {
				status = 2;
				break;
			}
		}

		if (status < 2) {
			foreach (l in Link.GetAll("AITarget", 0, player)) {
				local src = sLink(l).source;
				if (IsActiveHostileAI(src, player)) {
					status = 2;
					break;
				}
			}
		}

		if (status < 2) {
			foreach (l in Link.GetAll("AIAwareness", 0, player)) {
				local ai = sLink(l).source;
				if (!IsActiveHostileAI(ai, player)) {
					continue;
				}
				local aiMode = Property.Possessed(ai, "AI_Mode") ? Property.Get(ai, "AI_Mode") : 0;
				if (aiMode == 4 && !HasExclusiveOtherAttack(ai, player)) {
					status = 2;
					break;
				}
			}
		}

		if (status < 2 && cautionAlertLvl >= 1 && cautionAlertLvl <= 3) {
			foreach (l in Link.GetAll("AIInvest", 0, 0)) {
				local ai = sLink(l).source;
				local dest = sLink(l).dest;
				if (!IsActiveHostileAI(ai, player)) {
					continue;
				}
				if (IsLivingRivalAI(ai, dest, player)) {
					continue;
				}
				local alertLvl = AI.GetAlertLevel(ai);
				if (alertLvl < cautionAlertLvl) {
					continue;
				}
				status = 1;
				if (alertLvl > maxSearchAlert) {
					maxSearchAlert = alertLvl;
				}
			}

			if (cautionAlertLvl == 1) {
				foreach (l in Link.GetAll("AIAwareness", 0, player)) {
					local ai = sLink(l).source;
					if (!IsActiveHostileAI(ai, player)) {
						continue;
					}
					local linkLvl = LinkTools.LinkGetData(l, "Level");
					local linkFlags = LinkTools.LinkGetData(l, "Flags");
					if (linkLvl < 1 || (linkFlags & 0x8) == 0) {
						continue;
					}
					local alertLvl = AI.GetAlertLevel(ai);
					if (alertLvl < 1) {
						continue;
					}
					status = 1;
					if (alertLvl > maxSearchAlert) {
						maxSearchAlert = alertLvl;
					}
				}
			}
		}

		return { status = status, maxSearchAlert = maxSearchAlert };
	}

	function FormatStatusMsg(status, maxSearchAlert) {
		if (status == 2) {
			return "[DANGER]";
		}
		if (status == 1) {
			local showAlertLvl = GetConfigInt("detect_notify_show_alert_level", 0) != 0;
			if (showAlertLvl && maxSearchAlert > 0) {
				return "[CAUTION] (" + maxSearchAlert + ")";
			}
			return "[CAUTION]";
		}
		return null;
	}

	function ShowStatusMessage(status, maxSearchAlert) {
		local statusMsg = FormatStatusMsg(status, maxSearchAlert);
		if (statusMsg == null) {
			return;
		}
		local statusDur = GetConfigInt("detect_notify_status_duration", 1500);
		if (statusDur < 300) {
			statusDur = 300;
		}
		DarkUI.TextMessage(statusMsg, statusDur);
		print("[DetectNotify] Status changed -> " + statusMsg + ".");
	}

	function DrawHUD() {
		try {
			local player = Object.Named("Player");
			if (!player || !Object.Exists(player)) {
				return;
			}

			local st = g_DetectNotifyState;
			local simTime = Engine.SimTime();
			local detected = Quest.Exists("DrAchDetected") && Quest.Get("DrAchDetected") != 0;
			local repeatEnabled = GetConfigInt("detect_notify_repeat", 0) != 0;
			local statusEnabled = GetConfigInt("detect_notify_status", 1) != 0;
			local cautionAlertLvl = GetConfigInt("detect_notify_caution_alert_level", 2);

			local reloaded = (!st.initialized || player != st.lastPlayer || simTime < st.lastSimTime || (st.lastSimTime >= 0 && simTime - st.lastSimTime > 5000));
			st.lastPlayer = player;
			st.lastSimTime = simTime;

			if (reloaded) {
				st.initialized = true;
				st.wasDetected = detected;
				st.aiDetected = GetCurrentDetectors(player);
				st.aiClearedAt = {};
				st.lastStatus = statusEnabled ? EvaluateStatus(player, cautionAlertLvl).status : 0;
				st.lastStatusCheck = simTime;
				st.pendingLowerStatus = -1;
				st.pendingLowerSince = -1;
				st.lastDetectMsgTime = -10000;
				return;
			}

			local firstDetect = (!st.wasDetected && detected);
			if (st.wasDetected && !detected) {
				st.wasDetected = false;
				print("[DetectNotify] Detection state cleared (DrAchDetected=0).");
			}

			local curDetectors = {};
			local newDetectorId = 0;
			if (repeatEnabled || firstDetect) {
				curDetectors = GetCurrentDetectors(player);
				foreach (ai, _ in curDetectors) {
					if (!(ai in st.aiDetected)) {
						local cooledDown = !(ai in st.aiClearedAt) || (simTime - st.aiClearedAt[ai] >= 1000);
						if (cooledDown && newDetectorId == 0) {
							newDetectorId = ai;
						}
					}
					if (ai in st.aiClearedAt) {
						delete st.aiClearedAt[ai];
					}
				}
				foreach (oldAi, _ in st.aiDetected) {
					if (!(oldAi in curDetectors)) {
						st.aiClearedAt[oldAi] <- simTime;
					}
				}
				st.aiDetected = curDetectors;
			}

			local shouldNotifyDetect = firstDetect || (repeatEnabled && newDetectorId != 0);
			if (firstDetect) {
				st.wasDetected = true;
			}

			if (shouldNotifyDetect) {
				local detectorName = null;
				if (newDetectorId != 0) {
					detectorName = DescribeObj(newDetectorId);
				} else {
					foreach (ai, _ in curDetectors) {
						detectorName = DescribeObj(ai);
						break;
					}
				}
				local duration = GetConfigInt("detect_notify_duration", 4000);
				if (duration < 500) {
					duration = 500;
				}
				local showSource = GetConfigInt("detect_notify_show_source", 0) != 0;
				local msg = (showSource && detectorName != null) ? ("[DETECTED] by " + detectorName) : "[DETECTED]";
				DarkUI.TextMessage(msg, duration);
				st.lastDetectMsgTime = simTime;
				print("[DetectNotify] Player detected (DrAchDetected=" + (detected ? 1 : 0) + ")" + (detectorName != null ? (" by " + detectorName) : "") + ".");
			}

			if (statusEnabled && (shouldNotifyDetect || st.lastStatusCheck < 0 || simTime - st.lastStatusCheck >= 100)) {
				st.lastStatusCheck = simTime;
				local res = EvaluateStatus(player, cautionAlertLvl);
				local curStatus = res.status;

				if (curStatus > st.lastStatus) {
					st.pendingLowerStatus = -1;
					st.pendingLowerSince = -1;
					st.lastStatus = curStatus;
					if (!(curStatus == 2 && (shouldNotifyDetect || (simTime - st.lastDetectMsgTime) < 500))) {
						ShowStatusMessage(curStatus, res.maxSearchAlert);
					}
				} else if (curStatus < st.lastStatus) {
					local delay = (st.lastStatus == 2 && curStatus == 1) ? 400 : 500;
					if (st.pendingLowerStatus != curStatus) {
						st.pendingLowerStatus = curStatus;
						st.pendingLowerSince = simTime;
					} else if (simTime - st.pendingLowerSince >= delay) {
						st.lastStatus = curStatus;
						st.pendingLowerStatus = -1;
						st.pendingLowerSince = -1;
						if (curStatus == 1 && (simTime - st.lastDetectMsgTime) >= 500) {
							ShowStatusMessage(curStatus, res.maxSearchAlert);
						}
					}
				} else {
					st.pendingLowerStatus = -1;
					st.pendingLowerSince = -1;
				}
			}
		} catch (e) {
			print("[DetectNotify] Error in DrawHUD: " + e);
		}
	}
}

g_DetectNotifyOverlay <- DetectNotifyOverlay();
DarkOverlay.AddHandler(g_DetectNotifyOverlay);
print("[DetectNotify] Detection Notification v1.1.0 registered.");
