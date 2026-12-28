using System; using System.IO; using System.Text; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public class Lzx {
  byte[] src; int ip, end; uint bb; int bl; byte[] o; int op;
  int R0=1,R1=1,R2=1; byte[] ml=new byte[256+34*8], ll=new byte[249], al=new byte[8]; int btype, brem, blen; bool started; public bool Intel;
  class Huf { public int[] cnt=new int[17]; public int[] sym; public Huf(byte[] l){ foreach(var x in l) cnt[x]++; cnt[0]=0; int[] of=new int[18]; for(int i=1;i<17;i++) of[i+1]=of[i]+cnt[i]; sym=new int[l.Length]; for(int i=0;i<l.Length;i++) if(l[i]!=0) sym[of[l[i]]++]=i; } }
  Huf mt, lt, at;
  int Bit(){ if(bl==0){ int a= ip<end?src[ip]:0, b= ip+1<end?src[ip+1]:0; if(ip>end+4) throw new Exception("input overrun"); ip+=2; bb=(uint)(a|b<<8); bl=16; } bl--; return (int)(bb>>bl)&1; }
  int Bits(int n){ int v=0; while(n-->0) v=v<<1|Bit(); return v; }
  int Sym(Huf h){ int code=0,first=0,idx=0; for(int l=1;l<=16;l++){ code|=Bit(); int c=h.cnt[l]; if(code-first<c) return h.sym[idx+code-first]; idx+=c; first=(first+c)<<1; code<<=1; } throw new Exception("bad code"); }
  void Lens(byte[] t,int a,int b){ var p=new byte[20]; for(int i=0;i<20;i++) p[i]=(byte)Bits(4); var h=new Huf(p); int x=a; while(x<b){ int z=Sym(h); if(z==17){ int n=Bits(4)+4; while(n-->0&&x<b) t[x++]=0; } else if(z==18){ int n=Bits(5)+20; while(n-->0&&x<b) t[x++]=0; } else if(z==19){ int n=Bits(1)+4; int y=Sym(h); int v=(t[x]-y+17)%17; while(n-->0&&x<b) t[x++]=(byte)v; } else { t[x]=(byte)((t[x]-z+17)%17); x++; } } }
  int I32(){ int v=BitConverter.ToInt32(src,ip); ip+=4; return v; }
  void Frame(int n){ // n output bytes from current chunk
    if(!started){ started=true; if(Bit()==1){ Intel=true; Bits(16); Bits(16); } }
    int stop=op+n;
    while(op<stop){
      if(brem==0){ if(btype==3&&(blen&1)==1) ip++; btype=Bits(3); blen=brem=Bits(16)<<8|Bits(8);
        if(btype==1||btype==2){ if(btype==2){ for(int i=0;i<8;i++) al[i]=(byte)Bits(3); at=new Huf(al); } Lens(ml,0,256); Lens(ml,256,ml.Length); mt=new Huf(ml); Lens(ll,0,249); lt=new Huf(ll); }
        else if(btype==3){ if(bl==0) ip+=2; bl=0; R0=I32();R1=I32();R2=I32(); } else throw new Exception("block type "+btype); }
      int run=Math.Min(brem,stop-op); brem-=run; int e=op+run;
      if(btype==3){ Array.Copy(src,ip,o,op,run); ip+=run; op=e; continue; }
      while(op<e){ int m=Sym(mt); if(m<256){ o[op++]=(byte)m; continue; }
        m-=256; int len=m&7; if(len==7) len+=Sym(lt); len+=2; int s=m>>3, off;
        if(s==0) off=R0; else if(s==1){ off=R1; R1=R0; R0=off; } else if(s==2){ off=R2; R2=R0; R0=off; }
        else { int ex= s<4?0:Math.Min(17,s/2-1); int bas= 0; for(int i=0;i<s;i++) bas+=1<<(i<4?0:Math.Min(17,i/2-1)); int v;
          if(btype==2&&ex>=3){ v= ex>3?Bits(ex-3)<<3:0; v+=Sym(at); } else v=Bits(ex); off=bas-2+v; R2=R1;R1=R0;R0=off; }
        if(off>op||off<=0) throw new Exception("bad offset"); for(int i=0;i<len&&op<o.Length;i++){ o[op]=o[op-off]; op++; } }
      if(op>e) brem-=op-e;
    }
  }
  public byte[] Run(byte[] d,int p,int c,int u){ src=d; o=new byte[u]; int e=p+c;
    while(op<u){ if(p+2>e) throw new Exception("out of data at "+op); int us=32768, cs; if(d[p]==0xFF){ us=d[p+1]<<8|d[p+2]; cs=d[p+3]<<8|d[p+4]; p+=5; } else { cs=d[p]<<8|d[p+1]; p+=2; }
      ip=p; end=p+cs; bl=0; Frame(Math.Min(us,u-op)); p+=cs; } return o; }
}
// The opposite of Lzx: packs data the way the game's own files are packed. One LZX block per 32 KB chunk, 128 KB window. Returns null if the data does not get smaller.
public class LzxPack {
  const int Chunk=32768, Far=131072-3, Depth=48; static readonly int[] Bas=new int[34], Ex=new int[34]; static readonly byte[] SlotOf=new byte[131073];
  static LzxPack(){ int b=0; for(int i=0;i<34;i++){ Ex[i]=i<4?0:i/2-1; Bas[i]=b; for(int k=0;k<(1<<Ex[i])&&b+k<SlotOf.Length;k++) SlotOf[b+k]=(byte)i; b+=1<<Ex[i]; } }
  MemoryStream ms=new MemoryStream(); uint acc; int nb;
  void Put(int v,int n){ while(n-->0){ acc=acc<<1|(uint)((v>>n)&1); if(++nb==16) Word(); } }
  void Word(){ ms.WriteByte((byte)acc); ms.WriteByte((byte)(acc>>8)); acc=0; nb=0; }
  void Flush(){ if(nb>0){ acc<<=16-nb; Word(); } }
  // Code lengths no longer than max. Always at least two codes, so every table is complete.
  static byte[] Lens(int[] freq,int max){ int n=freq.Length; var f=(int[])freq.Clone(); int used=0; foreach(int x in f) if(x>0) used++; for(int i=0;used<2;i++) if(f[i]==0){ f[i]=1; used++; }
    while(true){ var w=new long[2*n]; var par=new int[2*n]; var live=new List<int>(); for(int i=0;i<n;i++) if(f[i]>0){ w[i]=f[i]; live.Add(i); } int next=n;
      while(live.Count>1){ int a=0; for(int i=1;i<live.Count;i++) if(w[live[i]]<w[live[a]]) a=i; int x=live[a]; live[a]=live[live.Count-1]; live.RemoveAt(live.Count-1); int b=0; for(int i=1;i<live.Count;i++) if(w[live[i]]<w[live[b]]) b=i; int y=live[b]; w[next]=w[x]+w[y]; par[x]=par[y]=next; live[b]=next++; }
      int root=next-1, top=0; var o=new byte[n]; for(int i=0;i<n;i++) if(f[i]>0){ int d=0; for(int q=i;q!=root;q=par[q]) d++; o[i]=(byte)Math.Min(d,255); top=Math.Max(top,d); } if(top<=max) return o; for(int i=0;i<n;i++) if(f[i]>0) f[i]=(f[i]+1)/2; } }
  static int[] Codes(byte[] l){ var c=new int[l.Length]; int code=0; for(int n=1;n<=16;n++){ for(int i=0;i<l.Length;i++) if(l[i]==n) c[i]=code++; code<<=1; } return c; }
  // A table is sent as the difference to the one before
  void Table(byte[] old,byte[] neu,int a,int b){ var sy=new List<int[]>(); var fr=new int[20];
    for(int x=a;x<b;){ int run=1; while(x+run<b&&neu[x+run]==neu[x]) run++; if(neu[x]==0&&run>=20){ run=Math.Min(run,51); sy.Add(new[]{18,run-20,5,-1}); fr[18]++; x+=run; } else if(neu[x]==0&&run>=4){ run=Math.Min(run,19); sy.Add(new[]{17,run-4,4,-1}); fr[17]++; x+=run; }
      else { int d=(old[x]-neu[x]+17)%17; fr[d]++; if(run>=4){ run=Math.Min(run,5); sy.Add(new[]{19,run-4,1,d}); fr[19]++; x+=run; } else { sy.Add(new[]{d,0,0,-1}); x++; } } }
    var l=Lens(fr,15); var c=Codes(l); for(int i=0;i<20;i++) Put(l[i],4); foreach(var q in sy){ Put(c[q[0]],l[q[0]]); Put(q[1],q[2]); if(q[3]>=0) Put(c[q[3]],l[q[3]]); } Array.Copy(neu,a,old,a,b-a); }
  static void Cost(int[] c,byte[] l){ for(int i=0;i<c.Length;i++) c[i]=l[i]==0?14:l[i]; }
  public static byte[] Pack(byte[] s){ return new LzxPack().Go(s); }
  byte[] Go(byte[] s){ int n=s.Length; var o=new MemoryStream(); var head=new int[65536]; for(int i=0;i<head.Length;i++) head[i]=-1; var prev=new int[n]; int R0=1,R1=1,R2=1; byte[] oml=new byte[528], oll=new byte[249];
    int[] cm=new int[528], cl=new int[249], ca=new int[8]; for(int i=0;i<528;i++) cm[i]=i<256?8:9; for(int i=0;i<249;i++) cl[i]=7; for(int i=0;i<8;i++) ca[i]=3;
    int[] cost=new int[Chunk+1], fl=new int[Chunk+1], fo=new int[Chunk+1], r0=new int[Chunk+1], r1=new int[Chunk+1], r2=new int[Chunk+1], at=new int[Chunk+1];
    for(int a=0;a<n;a+=Chunk){ int m=Math.Min(Chunk,n-a), b=a+m; var ln=new List<int>(); var of=new List<int>();
      for(int i=a;i<b;i++){ at[i-a]=ln.Count; if(i+2>=n) continue; int h=((s[i]|s[i+1]<<8|s[i+2]<<16)*0x9E5F31)>>8&65535, lim=Math.Min(257,b-i), best=2, c=head[h]; prev[i]=c; head[h]=i;
        for(int d=0;d<Depth&&c>=0&&i-c<=Far&&best<lim;d++,c=prev[c]){ if(s[c+best]!=s[i+best]) continue; int l=0; while(l<lim&&s[c+l]==s[i+l]) l++; if(l>best){ best=l; ln.Add(l); of.Add(i-c); } } } at[m]=ln.Count;
      byte[] ml=null,ll=null,al=null; var tl=new List<int>(); var to=new List<int>(); long aligned=0;
      for(int pass=0;pass<3;pass++){ for(int i=1;i<=m;i++) cost[i]=int.MaxValue; cost[0]=0; r0[0]=R0; r1[0]=R1; r2[0]=R2;
        for(int i=0;i<m;i++){ int k=cost[i]; if(k+cm[s[a+i]]<cost[i+1]){ cost[i+1]=k+cm[s[a+i]]; fl[i+1]=1; fo[i+1]=-1; r0[i+1]=r0[i]; r1[i+1]=r1[i]; r2[i+1]=r2[i]; }
          int lim=Math.Min(257,m-i); for(int q=0;q<3;q++){ int off=q==0?r0[i]:q==1?r1[i]:r2[i]; if(off>a+i) continue; int l=0, p=a+i; while(l<lim&&s[p+l]==s[p+l-off]) l++;
            for(int z=l>=64?l:2;z<=l;z++){ int w=k+cm[256+q*8+Math.Min(z-2,7)]+(z>=9?cl[z-9]:0); if(w<cost[i+z]) Step(i,z,q,w,q==0?r0[i]:off,q==0?r1[i]:q==1?r0[i]:r1[i],q==2?r0[i]:r2[i],cost,fl,fo,r0,r1,r2); } }
          int from=3; for(int j=at[i];j<at[i+1];j++){ int l=ln[j], off=of[j], v=off+2, t=SlotOf[v], x=Ex[t]; int w0=k+(x>=3?x-3+ca[(v-Bas[t])&7]:x); if(l>=64) from=l; for(int z=from;z<=l;z++){ int w=w0+cm[256+t*8+Math.Min(z-2,7)]+(z>=9?cl[z-9]:0); if(w<cost[i+z]) Step(i,z,v,w,off,r0[i],r1[i],cost,fl,fo,r0,r1,r2); } from=l+1; } }
        tl.Clear(); to.Clear(); for(int i=m;i>0;i-=fl[i]){ tl.Add(fl[i]); to.Add(fo[i]); } tl.Reverse(); to.Reverse();
        int[] fm=new int[528], ff=new int[249], fa=new int[8]; int pos=a; for(int i=0;i<tl.Count;i++){ int l=tl[i], v=to[i]; if(v<0) fm[s[pos]]++; else { int t=SlotOf[v]; fm[256+t*8+Math.Min(l-2,7)]++; if(l>=9) ff[l-9]++; if(Ex[t]>=3) fa[(v-Bas[t])&7]++; } pos+=l; }
        ml=Lens(fm,16); ll=Lens(ff,16); al=Lens(fa,7); Cost(cm,ml); Cost(cl,ll); aligned=-24; for(int i=0;i<8;i++) aligned+=fa[i]*(3-al[i]); for(int i=0;i<8;i++) ca[i]=aligned<=0?3:al[i]==0?7:al[i]; }
      ms.SetLength(0); if(a==0) Put(0,1); bool two=aligned>0; Put(two?2:1,3); Put(m>>8,16); Put(m&255,8); if(two) for(int i=0;i<8;i++) Put(al[i],3); Table(oml,ml,0,256); Table(oml,ml,256,528); Table(oll,ll,0,249);
      int[] kc=Codes(ml), kl=Codes(ll), ka=Codes(al); int at2=a; for(int i=0;i<tl.Count;i++){ int l=tl[i], v=to[i]; if(v<0) Put(kc[s[at2]],ml[s[at2]]); else { int t=SlotOf[v], y=256+t*8+Math.Min(l-2,7); Put(kc[y],ml[y]); if(l>=9) Put(kl[l-9],ll[l-9]); int g=v-Bas[t], x=Ex[t]; if(two&&x>=3){ Put(g>>3,x-3); Put(ka[g&7],al[g&7]); } else Put(g,x); } at2+=l; }
      Flush(); R0=r0[m]; R1=r1[m]; R2=r2[m]; int size=(int)ms.Length; if(size>=Chunk) return null;
      if(m<Chunk){ o.WriteByte(255); o.WriteByte((byte)(m>>8)); o.WriteByte((byte)m); } o.WriteByte((byte)(size>>8)); o.WriteByte((byte)size); ms.WriteTo(o); }
    o.Write(new byte[5],0,5); return o.Length<n?o.ToArray():null; }
  static void Step(int i,int z,int v,int w,int a,int b,int c,int[] cost,int[] fl,int[] fo,int[] r0,int[] r1,int[] r2){ cost[i+z]=w; fl[i+z]=z; fo[i+z]=v; r0[i+z]=a; r1[i+z]=b; r2[i+z]=c; }
}
public class Ent { public int Index; public byte[] Hash; public long Off; public int C,U; public byte Type; public uint Crc; public string Ext, Name; public int TocPos; }
public static class Bff {
  public static List<Ent> List(byte[] d){ int n=BitConverter.ToInt32(d,8), x118=BitConverter.ToInt32(d,0x118), x120=BitConverter.ToInt32(d,0x120); var r=new List<Ent>(); int nb=0x438+x118; int first=nb+16*n; long mn=long.MaxValue; for(int i=0;i<n&&x120>0x308;i++) mn=Math.Min(mn,BitConverter.ToInt64(d,nb+16*i));
    for(int i=0;i<n;i++){ int o=0x130+42*i; var e=new Ent{Index=i,TocPos=o,Hash=new byte[8],Off=BitConverter.ToInt64(d,o+8),C=BitConverter.ToInt32(d,o+16),U=BitConverter.ToInt32(d,o+20),Type=d[o+32],Crc=BitConverter.ToUInt32(d,o+34)}; Array.Copy(d,o,e.Hash,0,8); e.Ext=Encoding.ASCII.GetString(d,o+38,4).Replace("\0","");
      if(x120>0x308){ long q=first+BitConverter.ToInt64(d,nb+16*i)-mn; if(q>0&&q<d.Length&&q+1+d[q]<=d.Length) e.Name=Encoding.ASCII.GetString(d,(int)q+1,d[q]); } if(e.Name==null) e.Name="?"+i; r.Add(e); } return r; }
  public static byte[] Get(byte[] d,Ent e){ if(e.Type==0){ var o=new byte[e.U]; Array.Copy(d,(int)e.Off,o,0,e.U); return o; } if(e.Type==2) return new Lzx().Run(d,(int)e.Off,e.C,e.U); throw new Exception("type "+e.Type); }
  static uint[] T; public static uint Crc(byte[] d,int o,int n){ if(T==null){ T=new uint[256]; for(uint i=0;i<256;i++){ uint c=i; for(int k=0;k<8;k++) c=(c&1)!=0?0xEDB88320^(c>>1):c>>1; T[i]=c; } } uint r=0xFFFFFFFF; for(int i=0;i<n;i++) r=T[(r^d[o+i])&255]^(r>>8); return ~r; }
}
public static class Dds {
  public static string Info(byte[] d){ if(d.Length<128||d[0]!='D') return "not dds"; int f=BitConverter.ToInt32(d,80); string cc=(f&4)!=0?Encoding.ASCII.GetString(d,84,4):"RGB"+BitConverter.ToInt32(d,88)+((f&1)!=0?"A":""); return BitConverter.ToInt32(d,16)+"x"+BitConverter.ToInt32(d,12)+" "+cc+" mips "+BitConverter.ToInt32(d,28); }
  public static byte[] Dec(byte[] d,out int w,out int h){ h=BitConverter.ToInt32(d,12); w=BitConverter.ToInt32(d,16); var o=new byte[w*h*4]; int f=BitConverter.ToInt32(d,80), p=128;
    if((f&4)==0){ int bpp=BitConverter.ToInt32(d,88)/8; if(bpp<3) throw new Exception("bpp"); uint rm=BitConverter.ToUInt32(d,92); bool swap=rm==0xFF; for(int i=0;i<w*h;i++,p+=bpp){ o[i*4]=d[p+(swap?2:0)]; o[i*4+1]=d[p+1]; o[i*4+2]=d[p+(swap?0:2)]; o[i*4+3]=(f&1)!=0?d[p+3]:(byte)255; } return o; }
    string cc=Encoding.ASCII.GetString(d,84,4); int bs= cc=="DXT1"?8:16; if(cc!="DXT1"&&cc!="DXT3"&&cc!="DXT5") throw new Exception(cc);
    for(int y=0;y<h;y+=4) for(int x=0;x<w;x+=4,p+=bs){ int q=p+bs-8; int c0=d[q]|d[q+1]<<8, c1=d[q+2]|d[q+3]<<8; var c=new int[4,4]; int[] cs={c0,c1}; for(int i=0;i<2;i++){ c[i,0]=(cs[i]&31)*255/31; c[i,1]=((cs[i]>>5)&63)*255/63; c[i,2]=(cs[i]>>11)*255/31; c[i,3]=255; }
      for(int k=0;k<3;k++){ if(c0>c1||bs==16){ c[2,k]=(2*c[0,k]+c[1,k])/3; c[3,k]=(c[0,k]+2*c[1,k])/3; } else { c[2,k]=(c[0,k]+c[1,k])/2; c[3,k]=0; } } c[2,3]=255; c[3,3]=(c0>c1||bs==16)?255:0;
      ulong ab=0; int[] a=new int[8]; if(cc=="DXT5"){ a[0]=d[p]; a[1]=d[p+1]; for(int i=2;i<8;i++) a[i]= a[0]>a[1]?((8-i)*a[0]+(i-1)*a[1])/7 : i<6?((6-i)*a[0]+(i-1)*a[1])/5 : i==6?0:255; for(int i=0;i<6;i++) ab|=(ulong)d[p+2+i]<<(8*i); }
      for(int n=0;n<16;n++){ int X=x+n%4,Y=y+n/4; if(X>=w||Y>=h) continue; int s=(d[q+4+n/4]>>(n%4*2))&3, z=(Y*w+X)*4; for(int k=0;k<4;k++) o[z+k]=(byte)c[s,k]; if(cc=="DXT3") o[z+3]=(byte)(((d[p+n/2]>>((n&1)*4))&15)*17); if(cc=="DXT5") o[z+3]=(byte)a[(int)(ab>>(3*n))&7]; } }
    return o; }
  public static Bitmap Bmp(byte[] b,int w,int h){ var bm=new Bitmap(w,h,PixelFormat.Format32bppArgb); var l=bm.LockBits(new Rectangle(0,0,w,h),ImageLockMode.WriteOnly,PixelFormat.Format32bppArgb); Marshal.Copy(b,0,l.Scan0,b.Length); bm.UnlockBits(l); return bm; }
  public static void Sheet(List<string> names,List<byte[]> dds,string outp,int cols,int cell){ int rows=(dds.Count+cols-1)/cols; using(var bm=new Bitmap(cols*cell,rows*(cell+16))) using(var g=Graphics.FromImage(bm)) using(var ft=new Font("Arial",8)){ g.Clear(Color.FromArgb(70,90,110)); g.InterpolationMode=System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
      for(int i=0;i<dds.Count;i++){ int x=i%cols*cell,y=i/cols*(cell+16); try{ int w,h; var p=Dec(dds[i],out w,out h); using(var t=Bmp(p,w,h)){ float s=Math.Min((cell-6f)/w,(cell-6f)/h); g.DrawImage(t,x+3,y+15,w*s,h*s); } }catch(Exception ex){ g.DrawString(ex.Message,ft,Brushes.Red,x+4,y+30); } g.DrawString(names[i],ft,Brushes.Yellow,x+2,y+1); } bm.Save(outp); } }
}
