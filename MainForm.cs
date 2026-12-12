using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;
using System.Diagnostics;

namespace HectorFutbol;

public sealed class MainForm : Form
{
    private readonly WebView2 _view = new() { Dock = DockStyle.Fill };
    private ApiProxy? _apiProxy;
    private CoreWebView2Environment? _environment;
    private Panel? _splash;

    public MainForm()
    {
        Text = "Hector Futbol";
        Width = 1480;
        Height = 960;
        MinimumSize = new Size(1024, 700);
        StartPosition = FormStartPosition.CenterScreen;
        BackColor = Color.FromArgb(8, 18, 13);
        Controls.Add(_view);
        BuildSplash();
        Shown += MainForm_Shown;
        FormClosing += (_, _) => _apiProxy?.Dispose();
    }


    private void BuildSplash()
    {
        _splash = new Panel { Dock = DockStyle.Fill, BackColor = Color.FromArgb(8, 14, 18) };
        var mark = new Label { Text = "⚽", ForeColor = Color.FromArgb(230, 185, 79),
            Font = new Font("Segoe UI Emoji", 42), AutoSize = true, BackColor = Color.Transparent };
        var title = new Label { Text = "HECTOR TAKTİK", ForeColor = Color.FromArgb(238, 194, 91),
            Font = new Font("Segoe UI", 25, FontStyle.Bold), AutoSize = true, BackColor = Color.Transparent };
        var sub = new Label { Text = "FOOTBALL  ·  TACTICAL STUDIO", ForeColor = Color.FromArgb(151, 171, 163),
            Font = new Font("Segoe UI", 9, FontStyle.Bold), AutoSize = true, BackColor = Color.Transparent };
        var loading = new Label { Text = "TAKTİK TAHTASI HAZIRLANIYOR", ForeColor = Color.FromArgb(130, 151, 143),
            Font = new Font("Segoe UI", 8), AutoSize = true, BackColor = Color.Transparent };
        _splash.Controls.AddRange(new Control[] { mark, title, sub, loading });
        _splash.Resize += (_, _) =>
        {
            mark.Location = new Point((_splash.Width - mark.Width) / 2, Math.Max(100, _splash.Height / 2 - 105));
            title.Location = new Point((_splash.Width - title.Width) / 2, mark.Bottom + 4);
            sub.Location = new Point((_splash.Width - sub.Width) / 2, title.Bottom + 9);
            loading.Location = new Point((_splash.Width - loading.Width) / 2, sub.Bottom + 38);
        };
        Controls.Add(_splash);
        _splash.BringToFront();
    }

    private void HideSplash()
    {
        if (_splash is null) return;
        Controls.Remove(_splash);
        _splash.Dispose();
        _splash = null;
        _view.Focus();
    }

    private async void MainForm_Shown(object? sender, EventArgs e)
    {
        try
        {
            var userData = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "HectorFutbol", "WebView2");
            Directory.CreateDirectory(userData);

            _environment = await CoreWebView2Environment.CreateAsync(
                browserExecutableFolder: null,
                userDataFolder: userData);

            await _view.EnsureCoreWebView2Async(_environment);
            var core = _view.CoreWebView2;

            core.Settings.AreDefaultContextMenusEnabled = true;
            core.Settings.AreDevToolsEnabled = false;
            core.Settings.IsStatusBarEnabled = false;
            core.Settings.IsZoomControlEnabled = true;

            // Map the bundled interface to an internal HTTPS origin. No localhost server,
            // no external browser window, and no exposed API key in JavaScript.
            var webRoot = Path.Combine(AppContext.BaseDirectory, "wwwroot");
            if (!File.Exists(Path.Combine(webRoot, "index.html")))
                throw new FileNotFoundException("wwwroot/index.html bulunamadı.");

            core.SetVirtualHostNameToFolderMapping(
                "hector.local", webRoot, CoreWebView2HostResourceAccessKind.Allow);

            _apiProxy = new ApiProxy();
            _apiProxy.Register(core);

            core.NewWindowRequested += (_, args) =>
            {
                args.Handled = true;
                if (Uri.TryCreate(args.Uri, UriKind.Absolute, out var uri) &&
                    (uri.Scheme == Uri.UriSchemeHttps || uri.Scheme == Uri.UriSchemeHttp))
                {
                    Process.Start(new ProcessStartInfo(uri.AbsoluteUri) { UseShellExecute = true });
                }
            };

            core.NavigationStarting += (_, args) =>
            {
                if (!args.Uri.StartsWith("https://hector.local/", StringComparison.OrdinalIgnoreCase))
                    args.Cancel = true;
            };

            var loaded = new TaskCompletionSource<bool>();
            core.NavigationCompleted += (_, args) => loaded.TrySetResult(args.IsSuccess);
            _view.Source = new Uri("https://hector.local/index.html");
            var ok = await Task.WhenAny(loaded.Task, Task.Delay(TimeSpan.FromSeconds(18)));
            if (ok == loaded.Task && loaded.Task.Result)
                await Task.Delay(850);
            HideSplash();
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                "Hector Futbol başlatılamadı.\n\n" + ex.Message +
                "\n\nKurulumun WebView2 Runtime bileşenini yüklediğinden emin olun.",
                "Hector Futbol", MessageBoxButtons.OK, MessageBoxIcon.Error);
            Close();
        }
    }
}
