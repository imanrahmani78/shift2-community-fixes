using System; using System.Threading.Tasks;
// Replaces a small picture with the same picture taken from a larger one that ships with the game.
public static class Larger {
  static float[] Gray(byte[] p,int w,int h){ var g=new float[w*h]; for(int i=0;i<w*h;i++) g[i]=(p[i*4]*0.114f+p[i*4+1]*0.587f+p[i*4+2]*0.299f)*p[i*4+3]/255f; return g; }
  static double[] Integral(float[] g,int w,int h){ var t=new double[(w+1)*(h+1)]; for(int y=0;y<h;y++){ double r=0; for(int x=0;x<w;x++){ r+=g[y*w+x]; t[(y+1)*(w+1)+x+1]=t[y*(w+1)+x+1]+r; } } return t; }
  static void Cells(double[] t,int W,double x,double y,double w,double h,int cw,int ch,double[] o){ for(int j=0;j<ch;j++) for(int i=0;i<cw;i++){ int x0=(int)Math.Round(x+w*i/cw),x1=(int)Math.Round(x+w*(i+1)/cw),y0=(int)Math.Round(y+h*j/ch),y1=(int)Math.Round(y+h*(j+1)/ch); if(x1<=x0)x1=x0+1; if(y1<=y0)y1=y0+1; o[j*cw+i]=(t[y1*(W+1)+x1]-t[y0*(W+1)+x1]-t[y1*(W+1)+x0]+t[y0*(W+1)+x0])/((x1-x0)*(y1-y0)); } }
  static double Corr(double[] a,double[] b){ double ma=0,mb=0; int n=a.Length; for(int i=0;i<n;i++){ ma+=a[i]; mb+=b[i]; } ma/=n; mb/=n; double c=0,va=0,vb=0; for(int i=0;i<n;i++){ double p=a[i]-ma,q=b[i]-mb; c+=p*q; va+=p*p; vb+=q*q; } if(va<1||vb<1) return 0; if(Math.Abs(ma-mb)>12) return 0; return c/Math.Sqrt(va*vb); }
  // Finds the area of the big picture that the small one was cut from. Returns {x, y, width, height, score}.
  public static double[] Find(byte[] small,byte[] big){ int w,h,W,H; var s=Dds.Dec(small,out w,out h); var b=Dds.Dec(big,out W,out H); var si=Integral(Gray(s,w,h),w,h); var bi=Integral(Gray(b,W,H),W,H); double asp=(double)w/h;
    double maxH=Math.Min(H,W/asp); double bx=0,by=0,bh=maxH,best=-1;
    int cw=12,ch=Math.Max(4,(int)Math.Round(12/asp)); var a=new double[cw*ch]; var c=new double[cw*ch]; Cells(si,w,0,0,w,h,cw,ch,a);
    for(double hh=maxH;hh>=maxH*0.4;hh-=maxH/50) for(double y=0;y<=H-hh+0.01;y+=12) for(double x=0;x<=W-hh*asp+0.01;x+=12){ Cells(bi,W,x,y,hh*asp,hh,cw,ch,c); double r=Corr(a,c); if(r>best){ best=r;bx=x;by=y;bh=hh; } }
    cw=31; ch=(int)Math.Round(31/asp); a=new double[cw*ch]; c=new double[cw*ch]; Cells(si,w,0,0,w,h,cw,ch,a); best=-1;
    foreach(int st in new[]{4,1}){ double cx=bx,cy=by,cz=bh; for(int k=-4;k<=4;k++) for(int j=-4;j<=4;j++) for(int i=-4;i<=4;i++){ double hh=cz+k*st,x=cx+i*st,y=cy+j*st; if(x<0||y<0||hh>H||y+hh>H||x+hh*asp>W) continue; Cells(bi,W,x,y,hh*asp,hh,cw,ch,c); double r=Corr(a,c); if(r>best){ best=r;bx=x;by=y;bh=hh; } } }
    return new[]{bx,by,bh*asp,bh,best}; }
  static double Cub(double x){ x=Math.Abs(x); return x<1?1.5*x*x*x-2.5*x*x+1:x<2?-0.5*x*x*x+2.5*x*x-4*x+2:0; }
  public static byte[] Cut(byte[] big,double x,double y,double w,double h,int ow,int oh,bool dxt1){ int W,H; var s=Dds.Dec(big,out W,out H); var o=new byte[ow*oh*4]; double fx=w/ow,fy=h/oh,rx=Math.Max(1,fx),ry=Math.Max(1,fy);
    Parallel.For(0,oh,j=>{ for(int i=0;i<ow;i++){ double sx=x+(i+.5)*fx-.5,sy=y+(j+.5)*fy-.5; double n=0; var v=new double[4]; for(int q=(int)Math.Ceiling(sy-2*ry);q<=sy+2*ry;q++){ double wy=Cub((q-sy)/ry); if(wy==0) continue; int py=Math.Min(H-1,Math.Max(0,q)); for(int p=(int)Math.Ceiling(sx-2*rx);p<=sx+2*rx;p++){ double k=wy*Cub((p-sx)/rx); int px=Math.Min(W-1,Math.Max(0,p)); int z=(py*W+px)*4; n+=k; for(int c=0;c<4;c++) v[c]+=k*s[z+c]; } } for(int c=0;c<4;c++) o[(j*ow+i)*4+c]=(byte)Math.Min(255,Math.Max(0,Math.Round(v[c]/n))); } });
    return Hd.Save(o,ow,oh,false,dxt1); }
}
