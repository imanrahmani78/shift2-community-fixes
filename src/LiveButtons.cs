using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Threading;
// Shows keyboard keys or Xbox buttons in the menus, depending on what was used last. Changes the running game's memory only.
// The PC menus always draw the same slots of the button sheet. This moves the picture position of those slots to the row with the keys, and back.
public class LiveButtons : IDisposable {
  [StructLayout(LayoutKind.Sequential)] struct MBI { public IntPtr Base, AllocBase; public uint AllocProt, pad1; public IntPtr Size; public uint State, Protect, Type, pad2; }
  [DllImport("kernel32", SetLastError=true)] static extern IntPtr OpenProcess(uint a, bool i, int pid);
  [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
  [DllImport("kernel32")] static extern IntPtr VirtualQueryEx(IntPtr h, IntPtr a, out MBI m, IntPtr n);
  [DllImport("kernel32")] static extern bool ReadProcessMemory(IntPtr h, IntPtr a, byte[] b, IntPtr n, out IntPtr got);
  [DllImport("kernel32")] static extern bool WriteProcessMemory(IntPtr h, IntPtr a, byte[] b, IntPtr n, out IntPtr got);
  const float Cell=0.09375f; const uint Kind=0x00E124C8; // 48 of 512 pixels; marks a picture element in the 1.02 program
  public class Slot { public byte[] Pad, Key; }
  readonly Dictionary<uint,Slot> slots; readonly Dictionary<long,uint> found=new Dictionary<long,uint>(); IntPtr h; readonly object gate=new object();
  public LiveButtons(int pid, Dictionary<uint,Slot> s){ slots=s; h=OpenProcess(0x0438,false,pid); if(h==IntPtr.Zero) throw new Exception("Could not open the game"); }
  public void Dispose(){ lock(gate){ if(h!=IntPtr.Zero) CloseHandle(h); h=IntPtr.Zero; } }
  public int Count { get { lock(found) return found.Count; } }
  static byte[] Rect(string cell){ var p=cell.Split(','); float u=int.Parse(p[0])*Cell, v=int.Parse(p[1])*Cell; var b=new byte[16]; Buffer.BlockCopy(new[]{u,v,u+Cell,v+Cell},0,b,0,16); return b; }
  public static void Add(Dictionary<uint,Slot> to,string tag,string padCell,string keyCell){ to.Add(Convert.ToUInt32(tag,16),new Slot{Pad=Rect(padCell),Key=Rect(keyCell)}); }
  static bool Same(byte[] d,int i,byte[] r){ for(int k=0;k<16;k++) if(d[i+k]!=r[k]) return false; return true; }
  // d holds 60 bytes: kind, 0, own address, ... picture position at 16, name tag at 52. Everything has to match before anything is changed.
  bool Mine(byte[] d,int i,long at,out uint tag){ tag=0; if(BitConverter.ToUInt32(d,i)!=Kind || BitConverter.ToUInt32(d,i+8)!=(uint)(at-0x78)) return false; tag=BitConverter.ToUInt32(d,i+52); Slot s; return slots.TryGetValue(tag,out s) && (Same(d,i+16,s.Pad) || Same(d,i+16,s.Key)); }
  // Finds the button elements that exist now. New ones appear when another menu is loaded.
  public int Scan(){ lock(gate){ if(h==IntPtr.Zero) return 0; var f=new Dictionary<long,uint>(); long a=0x10000; MBI m; const int CH=4<<20; var d=new byte[CH+64]; IntPtr g;
    while(a<0x100000000L && VirtualQueryEx(h,(IntPtr)a,out m,(IntPtr)Marshal.SizeOf(typeof(MBI)))!=IntPtr.Zero){ long b=(long)m.Base, sz=(long)m.Size; if(sz<=0) break;
      if(m.State==0x1000 && m.Protect==4 && m.Type==0x20000) for(long off=0;off<sz;off+=CH){ int n=(int)Math.Min(CH+64,sz-off); if(!ReadProcessMemory(h,(IntPtr)(b+off),d,(IntPtr)n,out g) || (long)g!=n) continue; uint tag;
        for(int i=0;i+60<=n && i<CH;i+=4) if(d[i]==0xC8 && d[i+1]==0x24 && Mine(d,i,b+off+i,out tag)) f[b+off+i]=tag; }
      a=b+sz; }
    lock(found){ found.Clear(); foreach(var k in f) found[k.Key]=k.Value; } return f.Count; } }
  public int Show(bool keys){ int ok=0; lock(gate){ if(h==IntPtr.Zero) return 0; lock(found) foreach(var k in found){ var d=new byte[60]; IntPtr g; uint tag; if(!ReadProcessMemory(h,(IntPtr)k.Key,d,(IntPtr)60,out g) || !Mine(d,0,k.Key,out tag) || tag!=k.Value) continue;
      var want=keys?slots[tag].Key:slots[tag].Pad; if(Same(d,16,want) || (WriteProcessMemory(h,(IntPtr)(k.Key+16),want,(IntPtr)16,out g) && (long)g==16)) ok++; } } return ok; }
}
// Which device was used last. The keyboard and mouse only count while the game is in front.
public class LastInput {
  [StructLayout(LayoutKind.Sequential)] public struct Pad { public uint Packet; public ushort Buttons; public byte LT, RT; public short LX, LY, RX, RY; }
  [DllImport("xinput1_4", EntryPoint="XInputGetState")] static extern uint GetState(uint i, out Pad p);
  [DllImport("user32")] static extern short GetAsyncKeyState(int k);
  [DllImport("user32")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  int wait; readonly bool[] on=new bool[4]; bool noPad;
  public static bool Used(Pad p){ const int S=12000; return p.Buttons!=0 || p.LT>60 || p.RT>60 || Math.Abs((int)p.LX)>S || Math.Abs((int)p.LY)>S || Math.Abs((int)p.RX)>S || Math.Abs((int)p.RY)>S; }
  // F6 to F10 belong to the tuner; 0xC3 to 0xDA are pad buttons that Windows also reports as keys
  public static bool Counts(int k){ return k<=2 || (k>=8 && !(k>=0x75 && k<=0x79) && !(k>=0xC3 && k<=0xDA)); }
  // 1 = pad, 2 = keyboard or mouse, 0 = nothing pressed
  public int Read(int pid){ if(!noPad) try{ bool look=wait--<=0; if(look) wait=40; for(uint i=0;i<4;i++){ if(!on[i] && !look) continue; Pad p; on[i]=GetState(i,out p)==0; if(on[i] && Used(p)) return 1; } }catch(DllNotFoundException){ noPad=true; }
    uint f; GetWindowThreadProcessId(GetForegroundWindow(),out f); if(f!=pid) return 0; for(int k=1;k<0xFF;k++) if(Counts(k) && (GetAsyncKeyState(k)&0x8000)!=0) return 2; return 0; }
}
// Runs the two above on its own thread, so the tuner window never waits for it
public class ButtonSwitcher : IDisposable {
  readonly Thread t; volatile bool stop; public volatile string State="";
  public ButtonSwitcher(int pid, Dictionary<uint,LiveButtons.Slot> slots){ t=new Thread(delegate(){ Run(pid,slots); }); t.IsBackground=true; t.Priority=ThreadPriority.BelowNormal; t.Start(); }
  public void Dispose(){ stop=true; }
  void Run(int pid, Dictionary<uint,LiveButtons.Slot> slots){ try{ using(var b=new LiveButtons(pid,slots)){ var input=new LastInput(); bool keys=false; int next=Environment.TickCount; 
      while(!stop){ int u=input.Read(pid); if(u!=0 && (u==2)!=keys){ keys=u==2; b.Show(keys); if(keys) next=Environment.TickCount; }
        if(Environment.TickCount-next>=0){ b.Scan(); if(b.Show(keys)>0) State=keys?"keyboard":"pad"; next=Environment.TickCount+(keys?4000:15000); }
        Thread.Sleep(40); } b.Show(false); } }catch(Exception x){ State=x.Message; } }
}