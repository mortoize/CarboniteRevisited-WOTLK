using System.Diagnostics;
using System.Text;
using System.Text.RegularExpressions;

/// <summary>Copies legacy addon settings into Revisited's isolated SavedVariables files.</summary>
internal static class Program
{
    /// <summary>Maps original global variable names to the new addon's independent names.</summary>
    private static readonly IReadOnlyDictionary<string, string> VariableNames = new Dictionary<string, string>
    {
        ["NxData"] = "MCRLegacyData",
        ["NxCombatOpts"] = "MCRCombatOpts",
        ["NxMapOpts"] = "MCRMapOpts",
        ["NxCData"] = "MCRCharacterData",
        ["CarboniteTransferData"] = "MCRTransferData"
    };

    /// <summary>Lists or creates new settings copies without changing the originals.</summary>
    /// <param name="args">An optional game directory and the explicit --apply switch.</param>
    /// <returns>Zero on success; a nonzero value if the client is running or an operation fails.</returns>
    private static int Main(string[] args)
    {
        bool interactive = args.Length == 0;
        try
        {
            string gamePath = Path.GetFullPath(args.FirstOrDefault(argument => !argument.StartsWith("--", StringComparison.Ordinal))
                ?? @"E:\world of warcraft 3.3.5a hd");
            string accountRoot = Path.Combine(gamePath, "WTF", "Account");
            if (!Directory.Exists(accountRoot))
                throw new DirectoryNotFoundException("Nem talalom a WTF/Account konyvtarat: " + accountRoot);
            if (Process.GetProcessesByName("Wow").Length != 0 || Process.GetProcessesByName("Wow-64").Length != 0)
                throw new InvalidOperationException("Eloszor lepj ki teljesen a WoW kliensbol, majd inditsd ujra az importalot.");

            Console.WriteLine("Mortoize's Carbonite Revisited - beallitasimportalo");
            Console.WriteLine("Az eredeti fajlokat megtartja. Letezo Revisited-mentest nem ir felul.");
            var operations = FindOperations(accountRoot).ToArray();
            foreach (var operation in operations)
                Console.WriteLine((File.Exists(operation.Target) ? "KIHAGYVA (mar letezik): " : "UJ MASOLAT: ") + operation.Target);

            bool apply = args.Contains("--apply", StringComparer.OrdinalIgnoreCase);
            if (interactive && operations.Any(operation => !File.Exists(operation.Target)))
            {
                Console.Write("Letrehozzam a fenti uj masolatokat? [I/N]: ");
                apply = string.Equals(Console.ReadLine(), "I", StringComparison.OrdinalIgnoreCase);
            }
            int copied = 0;
            if (apply)
            {
                foreach (var operation in operations)
                {
                    if (File.Exists(operation.Target)) continue;
                    byte[] content = ConvertVariables(File.ReadAllBytes(operation.Source));
                    using var output = new FileStream(operation.Target, FileMode.CreateNew, FileAccess.Write, FileShare.None);
                    output.Write(content);
                    copied++;
                }
            }
            Console.WriteLine(apply ? $"Kesz: {copied} uj fajl. Az eredeti mentesek megmaradtak."
                : "Elonezet: nem tortent modositas. Parancssorbol az --apply kapcsoloval importalhatsz.");
            return 0;
        }
        catch (Exception exception)
        {
            Console.Error.WriteLine(exception.Message);
            return 1;
        }
        finally
        {
            if (interactive) { Console.WriteLine("Enter a bezarashoz."); Console.ReadLine(); }
        }
    }

    /// <summary>Enumerates only the supported addon files below the supplied account directory.</summary>
    /// <param name="accountRoot">The absolute WTF account root.</param>
    /// <returns>Source and destination pairs whose absolute paths stay inside that root.</returns>
    private static IEnumerable<(string Source, string Target)> FindOperations(string accountRoot)
    {
        if ((File.GetAttributes(accountRoot) & FileAttributes.ReparsePoint) != 0)
            throw new InvalidOperationException("A WTF/Account gyoker nem lehet atiranyitott konyvtar.");
        string prefix = Path.TrimEndingDirectorySeparator(Path.GetFullPath(accountRoot)) + Path.DirectorySeparatorChar;
        var options = new EnumerationOptions { RecurseSubdirectories = true, AttributesToSkip = FileAttributes.ReparsePoint };
        foreach (string source in Directory.EnumerateFiles(accountRoot, "*.lua", options))
        {
            string? name = Path.GetFileName(source) switch
            {
                "Carbonite.lua" => "ElvUI_CarboniteRevisited.lua",
                "CarboniteTransfer.lua" => "MCR_Transfer.lua",
                _ => null
            };
            string directory = Path.GetDirectoryName(source)!;
            if (name is null || !string.Equals(Path.GetFileName(directory), "SavedVariables", StringComparison.OrdinalIgnoreCase)) continue;
            string target = Path.GetFullPath(Path.Combine(directory, name));
            if (!Path.GetFullPath(source).StartsWith(prefix, StringComparison.OrdinalIgnoreCase)
                || !target.StartsWith(prefix, StringComparison.OrdinalIgnoreCase))
                throw new InvalidOperationException("Az import celja kilepne a megadott fiok konyvtarbol.");
            yield return (source, target);
        }
    }

    /// <summary>Renames only top-level assignments while preserving every original byte of the data.</summary>
    /// <param name="source">The original SavedVariables file bytes.</param>
    /// <returns>A byte-preserving copy with the supported variable names changed.</returns>
    private static byte[] ConvertVariables(byte[] source)
    {
        string text = Encoding.Latin1.GetString(source);
        bool changed = false;
        foreach (var pair in VariableNames)
        {
            text = Regex.Replace(text, @"(?m)^" + Regex.Escape(pair.Key) + @"(?=\s*=)", _ =>
            {
                changed = true;
                return pair.Value;
            });
        }
        if (!changed) throw new InvalidDataException("A forras nem tartalmaz ismert Carbonite-mentesvaltozot.");
        return Encoding.Latin1.GetBytes(text);
    }
}
