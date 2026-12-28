// Lists and exports the pictures inside many packs at once. Reads only; the backed-up original of a pack is used when there is one.
using System; using System.IO; using System.Linq; using System.Threading; using System.Threading.Tasks; using System.Collections.Concurrent; using System.Security.Cryptography;
public static class Surfaces {
    static string Source(string game, string originals, string pack) { string o = Path.Combine(originals, pack); return File.Exists(o) ? o : Path.Combine(game, pack); }
    // One line per picture: pack, name, SHA-1, size, format
    public static string[] List(string game, string originals, string[] packs, int threads) {
        var rows = new ConcurrentBag<string>();
        Parallel.ForEach(packs, new ParallelOptions { MaxDegreeOfParallelism = threads }, p => {
            var d = File.ReadAllBytes(Source(game, originals, p));
            using (var sha = SHA1.Create()) foreach (var e in Bff.List(d)) { if (e.Ext != "dds") continue;
                try { var x = Bff.Get(d, e); var i = Dds.Info(x).Split(' '); rows.Add(string.Join("\t", p, e.Name, BitConverter.ToString(sha.ComputeHash(x)).Replace("-", "").ToLower(), i[0], i[1])); }
                catch (Exception) { } } });   // a few pictures use formats that are never enlarged
        return rows.OrderBy(x => x, StringComparer.Ordinal).ToArray(); }
    public static int Export(string game, string originals, string[] packs, string[][] names, string[][] files, int threads) {
        int n = 0;
        Parallel.For(0, packs.Length, new ParallelOptions { MaxDegreeOfParallelism = threads }, i => {
            if (files[i].All(File.Exists)) return; var d = File.ReadAllBytes(Source(game, originals, packs[i])); var es = Bff.List(d);
            for (int k = 0; k < names[i].Length; k++) if (!File.Exists(files[i][k])) { var e = es.First(x => x.Name == names[i][k]); Hd.ToPng(Bff.Get(d, e), files[i][k]); Interlocked.Increment(ref n); } });
        return n; }
}