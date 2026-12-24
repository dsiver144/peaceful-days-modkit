using Game.Contracts.Services;
using Game.Contracts.Services.EventBus;
using Game.Contracts.Utils;
using Game.GodotProject.Scripts.DI;
using Game.GodotProject.Scripts.Mods;
using Godot;
using HarmonyLib;

namespace HelloWorld;

/// <summary>The game creates this class when it loads the mod.</summary>
public class HelloWorldMod : Mod {
	// Any of the game's services can be asked for like this.
	[Inject] private IGameLogger<HelloWorldMod> _logger = null!;
	[Inject] private IEventBus _events = null!;

	protected override void OnActivated() {
		_logger.LogInfo($"{Manifest.Name} {Manifest.Version} is on");
		_events.Subscribe<GameSessionStartedEvent>(e => _logger.LogInfo($"Hello, farmer! ({e.Kind})"));
	}
}

/// <summary>
/// Runs after the title screen has written the game's version. Harmony passes a private field in when a parameter has its
/// name after three underscores.
/// </summary>
[HarmonyPatch(typeof(TitleScreenHud), "RefreshVersion")]
static class GreetOnTitleScreen {
	static void Postfix(Label ___VersionLabel) => ___VersionLabel.Text += "  ·  Hello, world!";
}
