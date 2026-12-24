using Game.Contracts.Utils;
using Game.Core.Player;
using Game.GodotProject.Scripts.DI;
using Game.GodotProject.Scripts.Mods;
using Godot;
using HarmonyLib;

namespace Unlimitedstamina;

public class UnlimitedstaminaMod : Mod {
	[Inject] private IGameLogger<UnlimitedstaminaMod> _logger = null!;

	static UnlimitedstaminaMod Instance { get; set; } = null!;
	protected override void OnActivated() {
		Instance = this;
		_logger.LogInfo($"{Manifest.Name} {Manifest.Version} is on");
	}

	[HarmonyPatch(typeof(PlayerService), "LoseStaminaRaw")]
	public class LoseStaminaRawPatch {
		static bool Prefix(int value, bool canPassOut) {
			value = 0; // prevent stamina loss
			Instance._logger.LogInfo($"Preventing stamina loss: value={value}, canPassOut={canPassOut}");
			return false; // skip original method to prevent stamina loss
		}
	}
}
