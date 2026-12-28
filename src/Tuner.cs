using System; using System.Collections.Generic; using System.Diagnostics; using System.Drawing; using System.IO; using System.Runtime.InteropServices; using System.Text; using System.Threading; using System.Windows.Forms;
// Live camera tuning. Changes values in the running game's memory only; no game file is touched.
public class CamBase { public string Name; public float[] Pos, Ori, Head, ImpactPos, ImpactOri, SpeedPos, SpeedOri; public float Fov, FovMax; }
public class CamTuner : IDisposable {
  [StructLayout(LayoutKind.Sequential)] struct MBI { public IntPtr Base, AllocBase; public uint AllocProt, pad1; public IntPtr Size; public uint State, Protect, Type, pad2; }
  [DllImport("kernel32", SetLastError=true)] static extern IntPtr OpenProcess(uint a, bool i, int pid);
  [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
  [DllImport("kernel32")] static extern IntPtr VirtualQueryEx(IntPtr h, IntPtr a, out MBI m, IntPtr n);
  [DllImport("kernel32")] static extern bool ReadProcessMemory(IntPtr h, IntPtr a, byte[] b, IntPtr n, out IntPtr got);
  [DllImport("kernel32")] static extern bool WriteProcessMemory(IntPtr h, IntPtr a, byte[] b, IntPtr n, out IntPtr got);
  IntPtr h; readonly CamBase[] cams; public readonly Dictionary<long,CamBase> Found=new Dictionary<long,CamBase>();
  public CamTuner(int pid, CamBase[] c){ cams=c; h=OpenProcess(0x0438,false,pid); if(h==IntPtr.Zero) throw new Exception("Could not open the game (error "+Marshal.GetLastWin32Error()+")"); }
  public void Dispose(){ if(h!=IntPtr.Zero) CloseHandle(h); h=IntPtr.Zero; }
  byte[] Read(long a,int n){ var b=new byte[n]; IntPtr g; return ReadProcessMemory(h,(IntPtr)a,b,(IntPtr)n,out g) && (long)g==n ? b : null; }
  static bool Near(float a,float b){ return Math.Abs(a-b)<=Math.Abs(b)*1e-4f; }
  static bool Clip(byte[] d,int i){ return Near(BitConverter.ToSingle(d,i),0.1f) && Near(BitConverter.ToSingle(d,i+4),2500f) && Near(BitConverter.ToSingle(d,i+8),550f); }
  // A block is only trusted if its view distances and its name both match. Neither is ever changed by this tool.
  CamBase Check(long at){ var d=Read(at-80,192); if(d==null || !Clip(d,112)) return null; var s=Read(BitConverter.ToUInt32(d,0),32); if(s==null) return null;
    int z=Array.IndexOf(s,(byte)0); if(z<1) return null; string n=Encoding.ASCII.GetString(s,0,z); foreach(var c in cams) if(c.Name==n) return c; return null; }
  public int Scan(){ var f=new Dictionary<long,CamBase>(); long a=0x10000; MBI m; const int CH=4<<20;
    while(a<0x100000000L && VirtualQueryEx(h,(IntPtr)a,out m,(IntPtr)Marshal.SizeOf(typeof(MBI)))!=IntPtr.Zero){ long b=(long)m.Base, sz=(long)m.Size; if(sz<=0) break;
      if(m.State==0x1000 && (m.Protect&0x100)==0 && (m.Protect&0x44)!=0) for(long off=0;off<sz;off+=CH){ int n=(int)Math.Min(CH+16,sz-off); var d=Read(b+off,n); if(d==null) continue;
        for(int i=0;i+12<=n && i<CH;i+=4) if(Clip(d,i)){ long at=b+off+i-32; var c=Check(at); if(c!=null) f[at]=c; } }
      a=b+sz; }
    lock(Found){ Found.Clear(); foreach(var k in f) Found[k.Key]=k.Value; } return f.Count; }
  public bool Valid(){ lock(Found){ if(Found.Count==0) return false; foreach(var k in Found) if(Check(k.Key)!=k.Value) return false; return true; } }
  static void Put(byte[] d,int o,float[] v,float s){ for(int i=0;i<v.Length;i++) Buffer.BlockCopy(BitConverter.GetBytes(v[i]*s),0,d,o+4*i,4); }
  // v = head movement, crash shake, speed shake, field of view (1 = as installed), then helmet shown (0 or 1), seat up and forward in metres, tilt in radians
  public int Apply(float[] v){ int ok=0; lock(Found) foreach(var k in Found){ if(Check(k.Key)!=k.Value) continue; var c=k.Value; var x=Read(k.Key-48,160); if(x==null) continue; var y=(byte[])x.Clone();
      const int o=48; Put(y,o,c.Head,v[0]); Put(y,o+16,new[]{c.Fov,c.FovMax},v[3]); Put(y,o+44,c.ImpactPos,v[1]); Put(y,o+56,c.ImpactOri,v[1]); Put(y,o+72,c.SpeedPos,v[2]); Put(y,o+84,c.SpeedOri,v[2]);
      Put(y,0,new[]{c.Pos[0],c.Pos[1]+v[5],c.Pos[2]+v[6]},1); Put(y,12,new[]{c.Ori[0]+v[7],c.Ori[1],c.Ori[2]},1);
      // four on/off bytes: hide car, hide car looking back, show cockpit, show helmet
      if(c.Name=="HelmetCam" && y[o+108]<2 && y[o+109]<2 && y[o+110]<2 && y[o+111]<2) y[o+111]=(byte)(v[4]>0?1:0);
      bool same=true; for(int i=0;i<160;i++) if(x[i]!=y[i]) same=false; IntPtr g; if(same || (WriteProcessMemory(h,(IntPtr)(k.Key-48),y,(IntPtr)160,out g) && (long)g==160)) ok++; } return ok; }
}
// Borderless fullscreen: the game runs in its own windowed mode and the frame is taken off, so other windows can show on top.
public static class Borderless {
  public static void Raise(IntPtr h){ SetWindowPos(h,new IntPtr(-1),0,0,0,0,0x0013); } // back on top of everything, without taking focus from the game
  [StructLayout(LayoutKind.Sequential)] struct RECT { public int L,T,R,B; }
  [DllImport("user32", SetLastError=true)] static extern int GetWindowLong(IntPtr h,int i);
  [DllImport("user32", SetLastError=true)] static extern int SetWindowLong(IntPtr h,int i,int v);
  [DllImport("user32")] static extern bool SetWindowPos(IntPtr h,IntPtr after,int x,int y,int w,int ht,uint f);
  [DllImport("user32")] static extern bool GetWindowRect(IntPtr h,out RECT r);
  [DllImport("user32")] static extern bool IsIconic(IntPtr h);
  const int Frame=0x00CF0000; // caption, resize border, system menu, minimise and maximise boxes
  static readonly Encoding Raw=Encoding.GetEncoding(28591);
  [DllImport("dwmapi")] static extern int DwmSetWindowAttribute(IntPtr h,int a,ref int v,int size);
  static void NoLine(IntPtr h){ try{ int none=unchecked((int)0xFFFFFFFE), square=1; DwmSetWindowAttribute(h,34,ref none,4); DwmSetWindowAttribute(h,33,ref square,4); }catch(Exception){} } // Windows 11 can draw a thin line and round corners; older versions ignore this
  const int Edges=0x20301; // dialog, raised, sunken and static edges: they make the picture area smaller than the screen, which blurs it
  public static bool Fill(IntPtr h,Rectangle to){ if(h==IntPtr.Zero || IsIconic(h)) return false; int s=GetWindowLong(h,-16); if(s==0) return false; bool framed=(s&0x00C00000)==0x00C00000; if(s<0 && !framed && (GetWindowLong(h,-20)&8)!=0) return true; /* frameless and always on top: the game's own fullscreen, leave it alone */ RECT r; GetWindowRect(h,out r);
    if(!framed && (GetWindowLong(h,-20)&Edges)==0 && r.L==to.X && r.T==to.Y && r.R==to.Right && r.B==to.Bottom) return true;
    SetWindowLong(h,-16,s&~Frame); SetWindowLong(h,-20,GetWindowLong(h,-20)&~Edges); NoLine(h); SetWindowPos(h,new IntPtr(-2),to.X,to.Y,to.Width,to.Height,0x0030); GetWindowRect(h,out r); return r.L==to.X && r.T==to.Y && r.R==to.Right && r.B==to.Bottom; }
  static System.Text.RegularExpressions.Match Setting(string t){ var m=System.Text.RegularExpressions.Regex.Matches(t,"<prop name=\"Windowed\" windowed=\"([01])\" />"); if(m.Count!=1) throw new Exception("Windowed setting not found"); return m[0]; }
  public static bool IsOn(string file){ return File.Exists(file) && Setting(Raw.GetString(File.ReadAllBytes(file))).Groups[1].Value=="1"; }
  // Changes one character in the game's own display settings and keeps a copy of the first version.
  public static void Set(string file,string backup,bool on){ string t=Raw.GetString(File.ReadAllBytes(file)); var g=Setting(t).Groups[1]; if(!File.Exists(backup)) File.Copy(file,backup); File.WriteAllBytes(file,Raw.GetBytes(t.Remove(g.Index,1).Insert(g.Index,on?"1":"0"))); }
}
public static class DrivingMode {
  public static readonly string[] Names = { "Original", "Car fixes", "Community driving" };
  public static readonly string[] Parts = { "original", "carfixes", "driving" };
  static string Sha256(string path){
    if(!File.Exists(path)) return null;
    using(var s=File.OpenRead(path))
    using(var h=System.Security.Cryptography.SHA256.Create())
      return BitConverter.ToString(h.ComputeHash(s)).Replace("-","");
  }
  public static int Installed(string gameDir,string workDir){
    try{
      if(string.IsNullOrEmpty(gameDir) || string.IsNullOrEmpty(workDir)) return 0;
      string cur=Sha256(Path.Combine(gameDir,@"Pakfiles\PHYSICSMENU.bff"));
      if(cur==null) return 0;
      string drv=Sha256(Path.Combine(workDir,@"options\driving\new\Pakfiles\PHYSICSMENU.bff"));
      if(drv!=null && string.Equals(cur,drv,StringComparison.OrdinalIgnoreCase)) return 2;
      string fix=Sha256(Path.Combine(workDir,@"options\carfixes\new\Pakfiles\PHYSICSMENU.bff"));
      if(fix!=null && string.Equals(cur,fix,StringComparison.OrdinalIgnoreCase)) return 1;
    }catch{}
    return 0;
  }
  public static int Parse(string text){
    if(text==null) return -1;
    string t=text.Trim().ToLowerInvariant();
    for(int i=0;i<Parts.Length;i++) if(Parts[i]==t) return i;
    return -1;
  }
  public static string[] Plan(int installed,int wanted){
    if(wanted==installed || wanted<0 || wanted>2) return null;
    if(wanted==0) return installed>0 ? new[]{ "Undo", Parts[installed] } : null;
    return new[]{ "Install", Parts[wanted] };
  }
  public static string Command(string script,string gameDir,string workDir,int installed,int wanted){
    var p=Plan(installed,wanted); if(p==null) return null;
    string s=script.Replace("'","''"), g=gameDir.Replace("'","''"), w=workDir.Replace("'","''");
    return "& '"+s+"' -Action "+p[0]+" -Part "+p[1]+" -Game '"+g+"' -Work '"+w+"'; if ($LASTEXITCODE) { Write-Host ''; Read-Host 'Press Enter to close' } else { Write-Host 'Done.'; Start-Sleep 2 }";
  }
  public static string EncodedCommand(string cmd){
    return Convert.ToBase64String(Encoding.Unicode.GetBytes(cmd));
  }
}
public class TunerForm : Form {
  [DllImport("user32")] static extern bool RegisterHotKey(IntPtr h,int id,uint m,uint k);
  [DllImport("user32")] static extern bool UnregisterHotKey(IntPtr h,int id);
  const int N=8; public static readonly string[] Names={"Head movement","Crash shake","Speed shake","Field of view","Helmet frame","Seat height","Seat forward","View tilt"};
  static readonly int[] Default={100,100,100,100,1,0,0,0}, Step={5,5,5,5,1,1,1,1};
  public static readonly int[] Min={0,0,0,80,0,-15,-25,-10}, Max={300,200,300,130,1,15,25,10};
  public static readonly string[] Presets={"Current","Steady","Arcade","Simulation","Lively"};
  public static readonly int[][] PresetValues={ new[]{100,100,100,100}, new[]{40,30,0,100}, new[]{70,60,150,110}, new[]{150,100,120,95}, new[]{250,100,100,100} };
  readonly CamBase[] cams; readonly string save, display; readonly bool follow; bool frameless, seen; int gone; readonly Button win=new Button(); readonly Label note=new Label(); readonly int[] val=(int[])Default.Clone(); readonly TrackBar[] bar=new TrackBar[N]; readonly Label[] num=new Label[N], nam=new Label[N]; readonly Label state=new Label();
  string realGame, fixScript, workDir, drivingFile; int installedDriving, wantedDriving; volatile bool drivingRunning; volatile string drivingMsg;
  readonly Button[] drvBtn=new Button[3]; readonly Button drvApply=new Button(); readonly Label drvNote=new Label();
  readonly System.Windows.Forms.Timer timer=new System.Windows.Forms.Timer(); CamTuner tuner; int pid, sel, preset; public Dictionary<uint,LiveButtons.Slot> Buttons; ButtonSwitcher prompts; volatile bool busy; volatile string msg="Looking for the game..."; bool loading;
  protected override CreateParams CreateParams { get { var p=base.CreateParams; p.ExStyle|=0x08000000|0x8; return p; } }
  protected override bool ShowWithoutActivation { get { return true; } }
  public TunerForm(CamBase[] c,string file,string displayFile,bool withGame){ follow=withGame; cams=c; save=file; display=displayFile; try{ frameless=Borderless.IsOn(display); }catch{} Text="Shift 2 live tuning"; TopMost=true; FormBorderStyle=FormBorderStyle.FixedToolWindow; StartPosition=FormStartPosition.Manual; Location=new Point(40,40); BackColor=Color.FromArgb(24,26,30); ForeColor=Color.White; Font=new Font("Segoe UI",11f); AutoSize=true; AutoSizeMode=AutoSizeMode.GrowAndShrink; Padding=new Padding(10); Opacity=0.93;
    var t=new TableLayoutPanel{AutoSize=true,ColumnCount=3,Dock=DockStyle.Fill}; int em=Font.Height;
    for(int i=0;i<N;i++){ int n=i; nam[i]=new Label{AutoSize=true,Anchor=AnchorStyles.Left}; bar[i]=new TrackBar{Minimum=Min[i],Maximum=Max[i],Value=Default[i],TickStyle=TickStyle.None,AutoSize=false,Height=em*3/2,Width=em*13,LargeChange=Step[i]*2,SmallChange=Step[i]}; num[i]=new Label{AutoSize=true,Anchor=AnchorStyles.Right,MinimumSize=new Size(em*4,0),TextAlign=ContentAlignment.MiddleRight};
      bar[i].ValueChanged+=delegate{ if(loading) return; sel=n; preset=-1; val[n]=bar[n].Value; Changed(); }; t.Controls.Add(nam[i],0,i); t.Controls.Add(bar[i],1,i); t.Controls.Add(num[i],2,i); }
    var f=new FlowLayoutPanel{AutoSize=true,WrapContents=false}; for(int i=0;i<Presets.Length;i++){ int n=i; var b=new Button{Text=Presets[i],AutoSize=true,FlatStyle=FlatStyle.Flat}; b.Click+=delegate{ SetPreset(n); }; f.Controls.Add(b); } t.Controls.Add(f,0,N); t.SetColumnSpan(f,3);
    state.AutoSize=true; state.ForeColor=Color.FromArgb(150,220,160); t.Controls.Add(state,0,N+1); t.SetColumnSpan(state,3);
    var keys=new Label{AutoSize=true,ForeColor=Color.Silver,Text="F6 next setting   F7 less   F8 more   F9 hide/show   F10 next preset"}; t.Controls.Add(keys,0,N+2); t.SetColumnSpan(keys,3);
    win.AutoSize=true; win.FlatStyle=FlatStyle.Flat; win.Click+=delegate{ ToggleBorderless(); }; note.AutoSize=true; note.Anchor=AnchorStyles.Left; note.ForeColor=Color.Silver; t.Controls.Add(win,0,N+3); t.Controls.Add(note,1,N+3); t.SetColumnSpan(note,2); note.Text="Shows this window over the game";
    var dl=new Label{Text="Driving",AutoSize=true,Anchor=AnchorStyles.Left}; t.Controls.Add(dl,0,N+4);
    var df=new FlowLayoutPanel{AutoSize=true,WrapContents=false}; for(int i=0;i<3;i++){ int idx=i; var b=new Button{Text=DrivingMode.Names[i],AutoSize=true,FlatStyle=FlatStyle.Flat}; b.Click+=delegate{ SetDriving(idx); }; drvBtn[i]=b; df.Controls.Add(b); }
    drvApply.Text="Apply now"; drvApply.AutoSize=true; drvApply.FlatStyle=FlatStyle.Flat; drvApply.Visible=false; drvApply.Click+=delegate{ ApplyDrivingNow(); }; df.Controls.Add(drvApply);
    t.Controls.Add(df,1,N+4); t.SetColumnSpan(df,2);
    drvNote.AutoSize=true; drvNote.ForeColor=Color.Silver; t.Controls.Add(drvNote,0,N+5); t.SetColumnSpan(drvNote,3);
    Controls.Add(t);
    try{ if(File.Exists(save)){ var p=File.ReadAllText(save).Split(','); for(int i=0;i<N && i<p.Length;i++) val[i]=Math.Max(Min[i],Math.Min(Max[i],int.Parse(p[i]))); preset=Array.FindIndex(PresetValues,delegate(int[] q){ for(int i=0;i<4;i++) if(q[i]!=val[i]) return false; return true; }); } }catch{ Array.Copy(Default,val,N); preset=0; }
    Show2(); timer.Interval=1000; timer.Tick+=delegate{ Tick(); }; }
  protected override void OnShown(EventArgs e){ base.OnShown(e); string bad=""; for(int i=0;i<5;i++) if(!RegisterHotKey(Handle,i+1,i==1||i==2?0u:0x4000u,(uint)(0x75+i))) bad+=" F"+(6+i); if(bad!="") Text+=" (keys in use elsewhere:"+bad+")"; timer.Start(); keyTimer.Interval=30; keyTimer.Tick+=delegate{ ReadKeys(); }; keyTimer.Start(); if(follow) BeginInvoke((MethodInvoker)Hide); }
  protected override void OnFormClosed(FormClosedEventArgs e){ timer.Stop(); keyTimer.Stop(); for(int i=1;i<=5;i++) UnregisterHotKey(Handle,i); if(prompts!=null) prompts.Dispose(); if(tuner!=null && !busy) tuner.Dispose(); base.OnFormClosed(e); }
  protected override void WndProc(ref Message m){ if(m.Msg==0x312 && !GameInFront()) Key(m.WParam.ToInt32()); base.WndProc(ref m); }
  // The game can keep Windows hotkeys from arriving while it is in front, so then the keys are read directly. Otherwise the hotkeys are used.
  [DllImport("user32")] static extern short GetAsyncKeyState(int k);
  [DllImport("user32")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);
  readonly System.Windows.Forms.Timer keyTimer=new System.Windows.Forms.Timer(); readonly KeyRepeat keyState=new KeyRepeat();
  bool GameInFront(){ if(pid==0) return false; uint f; GetWindowThreadProcessId(GetForegroundWindow(),out f); return f==pid; }
  void ReadKeys(){ bool front=GameInFront(); for(int id=1;id<=5;id++) if(keyState.Step(id,(GetAsyncKeyState(0x74+id)&0x8000)!=0,Environment.TickCount) && front) Key(id); }
  public class KeyRepeat { readonly bool[] down=new bool[6]; readonly int[] next=new int[6];
    // true when a key was just pressed, and again and again while F7 or F8 (2 and 3) is held
    public bool Step(int id,bool pressed,int now){ if(!pressed){ down[id]=false; return false; } if(!down[id]){ down[id]=true; next[id]=now+450; return true; } if((id==2||id==3) && now-next[id]>=0){ next[id]=now+60; return true; } return false; } }
  public void Key(int id){ if(id==1){ sel=(sel+1)%N; Show2(); } else if(id==2||id==3){ val[sel]=Math.Max(Min[sel],Math.Min(Max[sel],val[sel]+(id==2?-Step[sel]:Step[sel]))); preset=-1; Changed(); } else if(id==4){ Visible=!Visible; if(game!=IntPtr.Zero && pid!=0) Cover(game); if(Visible) Borderless.Raise(Handle); } else if(id==5) SetPreset((preset+1)%Presets.Length); }
  public void SetPreset(int n){ preset=n; Array.Copy(PresetValues[n],val,4); Changed(); }
  public int[] Values { get { return (int[])val.Clone(); } }
  public void InitDriving(string gameDir,string shift2FixScript,string work){
    realGame=gameDir; fixScript=shift2FixScript; workDir=work; drivingFile=string.IsNullOrEmpty(work)?null:Path.Combine(work,"driving.txt");
    installedDriving=DrivingMode.Installed(realGame,workDir); wantedDriving=installedDriving;
    try{
      if(drivingFile!=null && File.Exists(drivingFile)){
        int parsed=DrivingMode.Parse(File.ReadAllText(drivingFile));
        if(parsed>=0){ wantedDriving=parsed; if(wantedDriving==installedDriving) File.Delete(drivingFile); }
      }
    }catch{}
    Show2();
  }
  public int DrivingChoice { get { return wantedDriving; } }
  public int DrivingInstalled { get { return installedDriving; } }
  public void SetDriving(int n){
    if(n<0 || n>2) return;
    wantedDriving=n; drivingMsg=null;
    try{
      if(drivingFile!=null){
        if(wantedDriving!=installedDriving) File.WriteAllText(drivingFile,DrivingMode.Parts[wantedDriving]);
        else if(File.Exists(drivingFile)) File.Delete(drivingFile);
      }
    }catch{}
    Show2();
  }
  void LaunchDriving(bool closeAfter){
    if(drivingRunning || string.IsNullOrEmpty(fixScript)) return;
    var ps=Process.GetProcessesByName("shift2u"); foreach(var p in ps) p.Dispose();
    if(ps.Length>0){ drivingMsg="Close the game first"; Show2(); return; }
    string cmd=DrivingMode.Command(fixScript,realGame,workDir,installedDriving,wantedDriving);
    if(cmd==null) return;
    try{ if(drivingFile!=null && File.Exists(drivingFile)) File.Delete(drivingFile); }catch{}
    var psi=new ProcessStartInfo("powershell.exe","-NoProfile -ExecutionPolicy Bypass -EncodedCommand "+DrivingMode.EncodedCommand(cmd));
    psi.UseShellExecute=true;
    if(closeAfter){
      try{ Process.Start(psi); }catch(Exception x){ drivingMsg=x.Message; Show2(); return; }
      Close();
    } else {
      Process proc;
      try{ proc=Process.Start(psi); }catch(Exception x){ drivingMsg=x.Message; Show2(); return; }
      drivingRunning=true; drivingMsg="Applying in a new window (Windows asks permission)..."; Show2();
      ThreadPool.QueueUserWorkItem(delegate{
        try{ if(proc!=null){ proc.WaitForExit(); proc.Dispose(); } }catch{}
        installedDriving=DrivingMode.Installed(realGame,workDir); wantedDriving=installedDriving; drivingRunning=false; drivingMsg=null;
        try{ if(!IsDisposed) BeginInvoke((MethodInvoker)Show2); }catch{}
      });
    }
  }
  void ApplyDrivingNow(){ LaunchDriving(false); }
  void ToggleBorderless(){ var ps=Process.GetProcessesByName("shift2u"); foreach(var p in ps) p.Dispose(); if(ps.Length>0){ note.Text="Close the game first, then click again"; return; }
    try{ Borderless.Set(display,Path.Combine(Path.GetDirectoryName(save),"graphicsconfig.before.xml"),!frameless); frameless=Borderless.IsOn(display); note.Text="Saved. Start the game with this window open"; }catch(Exception x){ note.Text=x.Message; } Show2(); }
  float[] Factors(){ var f=new float[N]; for(int i=0;i<7;i++) f[i]=val[i]/100f; f[4]=val[4]; f[7]=(float)(val[7]*Math.PI/180); return f; }
  static string Show(int i,int v){ return i<4 ? v+"%" : i==4 ? (v>0?"on":"off") : (v>0?"+":"")+v+(i==7?"\u00B0":" cm"); }
  void Changed(){ Show2(); if(tuner!=null && !busy) tuner.Apply(Factors()); try{ File.WriteAllText(save,string.Join(",",val)); }catch{} }
  void Show2(){ loading=true; for(int i=0;i<N;i++){ bar[i].Value=val[i]; num[i].Text=Show(i,val[i]); nam[i].Text=(i==sel?"> ":"   ")+Names[i]; nam[i].ForeColor=i==sel?Color.FromArgb(255,190,80):Color.White; } loading=false; win.Text="Borderless: "+(frameless?"on":"off"); state.Text=(preset>=0?"Preset: "+Presets[preset]:"Preset: custom")+"   |   "+msg+(prompts!=null && prompts.State!="" ? "   |   Buttons: "+prompts.State : "");
    for(int i=0;i<3;i++){ bool on=i==wantedDriving; drvBtn[i].ForeColor=on?Color.FromArgb(255,190,80):Color.White; drvBtn[i].BackColor=on?Color.FromArgb(46,50,58):Color.FromArgb(24,26,30); }
    bool pending=wantedDriving!=installedDriving;
    drvApply.Visible=pending && pid==0 && !drivingRunning && !string.IsNullOrEmpty(fixScript);
    drvNote.ForeColor=pending?Color.FromArgb(255,190,80):Color.Silver;
    drvNote.Text=drivingMsg!=null?drivingMsg:pending && pid!=0?"Saved. Applies when the game closes (Windows asks permission)":pending?"Saved. Click Apply now, or it applies after you play (Windows asks permission)":installedDriving==0?"Off by default. Original game driving":"Active: "+DrivingMode.Names[installedDriving]; }
  // The Vulkan version can be shown straight on the screen, over every other window, when its window is exactly as big as the screen.
  // One extra row below the edge prevents that. Only while this window is open, so the game's picture is exact the rest of the time.
  public bool Vulkan; IntPtr game;
  public static Rectangle Area(Rectangle screen,bool extra){ return new Rectangle(screen.X,screen.Y,screen.Width,screen.Height+(extra?1:0)); }
  void Cover(IntPtr w){ game=w; Borderless.Fill(w,Area(Screen.FromHandle(w).Bounds,Vulkan && Visible)); }
  void Tick(){ if(busy) return; try{ var ps=Process.GetProcessesByName("shift2u"); int now=ps.Length==1?ps[0].Id:0; IntPtr w=now!=0?ps[0].MainWindowHandle:IntPtr.Zero; foreach(var p in ps) p.Dispose();
      if(ps.Length>0){ seen=true; gone=0; }
      else {
        if(seen || follow) gone++;
        if(seen && gone>=2 && !drivingRunning && wantedDriving!=installedDriving && !string.IsNullOrEmpty(fixScript)){
          LaunchDriving(follow);
          if(follow) return;
        }
        if(follow && gone>(seen?5:120)){ Close(); return; }
      }
      if(w!=IntPtr.Zero) Cover(w);
      if(now!=pid){ if(tuner!=null) tuner.Dispose(); tuner=null; pid=now; if(prompts!=null) prompts.Dispose(); prompts=now!=0 && Buttons!=null ? new ButtonSwitcher(now,Buttons) : null; }
      if(now==0){ msg=ps.Length>1?"More than one copy of the game is running":"Waiting for the game"; Show2(); return; }
      if(tuner==null) tuner=new CamTuner(now,cams);
      if(tuner.Valid()){ int n=tuner.Apply(Factors()); msg="Live"+(n==tuner.Found.Count?"":" (some values could not be set)"); }
      else { busy=true; msg="Finding the camera..."; var t=tuner; ThreadPool.QueueUserWorkItem(delegate{ try{ int n=t.Scan(); msg=n>0?"Live":"Camera not loaded yet"; if(n==0) Thread.Sleep(4000); }catch(Exception x){ msg=x.Message; } busy=false; }); }
    }catch(Exception x){ msg=x.Message; } if(Visible) Borderless.Raise(Handle); Show2(); }
}