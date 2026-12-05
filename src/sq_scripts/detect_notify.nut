// Detection Notification mod (detect_notify.kpf)
// Standalone notification overlay that watches the native DrAchDetected mission quest variable
// (set by AchPlayerDetected on Creature AIs when Alertness >= 3 and AIAwareness to Player >= 3
// without NoStatDetect), matching the end-level Detected? stat and Steam Ghost achievement.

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
	lastPlayer = 0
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

	function FindDetector(player) {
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
			local linkLvl = LinkTools.LinkGetData(l, "Level");
			if (linkLvl < 3) {
				continue;
			}
			if (AI.GetAlertLevel(ai) < 3) {
				continue;
			}
			return DescribeObj(ai);
		}
		return null;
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

			local reloaded = (!st.initialized || player != st.lastPlayer || simTime < st.lastSimTime || (st.lastSimTime >= 0 && simTime - st.lastSimTime > 5000));
			st.lastPlayer = player;
			st.lastSimTime = simTime;

			if (reloaded) {
				st.initialized = true;
				st.wasDetected = detected;
				return;
			}

			if (!st.wasDetected && detected) {
				st.wasDetected = true;
				local detector = FindDetector(player);
				local duration = GetConfigInt("detect_notify_duration", 4000);
				if (duration < 500) {
					duration = 500;
				}
				local showSource = GetConfigInt("detect_notify_show_source", 0) != 0;
				local msg = (showSource && detector != null) ? ("[DETECTED] by " + detector) : "[DETECTED]";
				DarkUI.TextMessage(msg, duration);
				print("[DetectNotify] Player detected (DrAchDetected=1)" + (detector != null ? (" by " + detector) : "") + ".");
			} else if (st.wasDetected && !detected) {
				st.wasDetected = false;
				print("[DetectNotify] Detection state cleared (DrAchDetected=0).");
			}
		} catch (e) {
			print("[DetectNotify] Error in DrawHUD: " + e);
		}
	}
}

g_DetectNotifyOverlay <- DetectNotifyOverlay();
DarkOverlay.AddHandler(g_DetectNotifyOverlay);
print("[DetectNotify] Detection Notification v1.0 registered.");
