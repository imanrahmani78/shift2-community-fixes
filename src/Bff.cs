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
