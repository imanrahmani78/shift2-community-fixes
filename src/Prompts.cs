using System; using System.IO; using System.Collections.Generic; using System.Drawing; using System.Drawing.Drawing2D; using System.Drawing.Imaging; using System.Runtime.InteropServices;
// Controller button pictures and menu text
public static class Prompts {
  const int Cell = 48;   // size of one button in the original 512x512 sheet
  static byte[] Read(Bitmap b){ var d=b.LockBits(new Rectangle(0,0,b.Width,b.Height),ImageLockMode.ReadOnly,PixelFormat.Format32bppArgb); var p=new byte[b.Width*b.Height*4]; Marshal.Copy(d.Scan0,p,0,p.Length); b.UnlockBits(d); return p; }
  static Bitmap ToBitmap(byte[] p,int w,int h){ var b=new Bitmap(w,h,PixelFormat.Format32bppArgb); var d=b.LockBits(new Rectangle(0,0,w,h),ImageLockMode.WriteOnly,b.PixelFormat); Marshal.Copy(p,0,d.Scan0,p.Length); b.UnlockBits(d); return b; }

  // One icon: the white source tinted, on a dark shape that also fills its cut-outs, so it reads on any background
  static Bitmap Icon(string file,int rgb){
    byte[] s; int w,h; using(var f=new Bitmap(file)) using(var b=new Bitmap(f.Width+24,f.Height+24,PixelFormat.Format32bppArgb)){ using(var g=Graphics.FromImage(b)) g.DrawImage(f,new Rectangle(12,12,f.Width,f.Height)); w=b.Width; h=b.Height; s=Read(b); }
    var outside=new bool[w*h]; var q=new Queue<int>(); q.Enqueue(0); outside[0]=true;
    while(q.Count>0){ int i=q.Dequeue(),x=i%w,y=i/w; for(int k=0;k<4;k++){ int X=x+(k==0?1:k==1?-1:0),Y=y+(k==2?1:k==3?-1:0); if(X<0||Y<0||X>=w||Y>=h) continue; int j=Y*w+X; if(!outside[j]&&s[j*4+3]<128){ outside[j]=true; q.Enqueue(j); } } }
    const int R=7; var o=new byte[s.Length]; int tr=(rgb>>16)&255,tg=(rgb>>8)&255,tb=rgb&255;
    for(int y=0;y<h;y++) for(int x=0;x<w;x++){ double near=99; if(!outside[y*w+x]) near=0; else for(int j=-R-1;j<=R+1;j++) for(int i=-R-1;i<=R+1;i++){ int X=x+i,Y=y+j; if(X>=0&&Y>=0&&X<w&&Y<h&&!outside[Y*w+X]) near=Math.Min(near,Math.Sqrt(i*i+j*j)); }
      double back=Math.Max(0,Math.Min(1,R+.5-near)), a=s[(y*w+x)*4+3]/255.0, all=a+back*(1-a); int p=(y*w+x)*4; double u=all>0?a/all:0;
      o[p]=(byte)(24+(tb-24)*u); o[p+1]=(byte)(21+(tg-21)*u); o[p+2]=(byte)(20+(tr-20)*u); o[p+3]=(byte)Math.Round(all*255); }
    return ToBitmap(o,w,h); }

  // Enlarges the button sheet and replaces cells. map: "column,row" = "file name|RRGGBB|size in the cell"
  public static byte[] Sheet(byte[] dds,int scale,string dir,System.Collections.IDictionary map){
    int w,h; var s=Dds.Dec(dds,out w,out h); if(w!=512||h!=512) throw new Exception("Unexpected button sheet size "+w+"x"+h);
    int W=w*scale,c=Cell*scale; var big=Hd.Up(s,w,h,scale,1.8);
    foreach(System.Collections.DictionaryEntry m in map){ var at=((string)m.Key).Split(','); var v=((string)m.Value).Split('|'); int cx=int.Parse(at[0])*c,cy=int.Parse(at[1])*c; double size=double.Parse(v[2],System.Globalization.CultureInfo.InvariantCulture);
      byte[] cell; using(var ic=Icon(Path.Combine(dir,v[0]+".png"),Convert.ToInt32(v[1],16))) using(var b=new Bitmap(c,c,PixelFormat.Format32bppArgb)){ using(var g=Graphics.FromImage(b)){ g.InterpolationMode=InterpolationMode.HighQualityBicubic; g.PixelOffsetMode=PixelOffsetMode.HighQuality; float z=(float)(c*size*ic.Width/(ic.Width-24)); if(z>c) z=c; g.DrawImage(ic,(c-z)/2,(c-z)/2,z,z); } cell=Read(b); }
      for(int y=0;y<c;y++) Array.Copy(cell,y*c*4,big,((cy+y)*W+cx)*4,c*4); }
    return Hd.Save(big,W,h*scale,false,false); }

  // Letters are stored as distance to their edge (127 = edge). A steeper slope there gives a crisper edge; the shape stays the same.
  public static byte[] Text(byte[] dds,double slope){ int w=BitConverter.ToInt32(dds,16),h=BitConverter.ToInt32(dds,12); if(dds.Length!=128+w*h||BitConverter.ToInt32(dds,88)!=8) throw new Exception("Unexpected font picture");
    var o=(byte[])dds.Clone(); for(int i=128;i<o.Length;i++) o[i]=(byte)Math.Max(0,Math.Min(255,Math.Round(127+(dds[i]-127)*slope))); return o; }

  // Letter widths are whole pixels, cut off instead of rounded up, which squeezes thin letters together. Only letters that lost over a third of a pixel get it back, so lines stay about as long
  public static byte[] Widths(byte[] f,int sheetWidth){ int p=0x14+BitConverter.ToInt32(f,0x10)+8,n=BitConverter.ToInt32(f,p),uv=p+4+2*n,wd=uv+16*n; if(n<1||wd+4*n+12!=f.Length||BitConverter.ToInt32(f,f.Length-4)!=0x1234ABCD) throw new Exception("Unexpected font layout file");
    var o=(byte[])f.Clone(); for(int i=0;i<n;i++){ int old=BitConverter.ToInt32(f,wd+4*i); double real=(BitConverter.ToSingle(f,uv+16*i+8)-BitConverter.ToSingle(f,uv+16*i))*sheetWidth; int v=(int)Math.Ceiling(real-.35); if(old>0&&v==old+1) Array.Copy(BitConverter.GetBytes(v),0,o,wd+4*i,4); } return o; }
}
