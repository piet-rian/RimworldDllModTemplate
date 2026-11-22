using HarmonyLib;
using Verse;

namespace RimworldDllModTemplate;

public sealed class TemplateMod : Mod
{
    internal const string SampleInput = "rimworld DLL template smoke test";

    public TemplateMod(ModContentPack content) : base(content)
    {
        new Harmony(content.PackageId).PatchAll(typeof(TemplateMod).Assembly);
        GenText.CapitalizeFirst(SampleInput);
    }
}

[HarmonyPatch(typeof(GenText), nameof(GenText.CapitalizeFirst), typeof(string))]
internal static class CapitalizeFirstPatch
{
    private static void Postfix(string __0, string __result)
    {
        if (__0 == TemplateMod.SampleInput)
        {
            Log.Message($"[RimworldDllModTemplate] Harmony postfix ran: {__result}");
        }
    }
}
