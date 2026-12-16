((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
ls(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.ah(f,v,v,v,v,v,v,C.V):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.Gw(l,r)
if(w==null)w=B.dm(l,r)}else w=g
return new A.QA(e,d,o,x,k,w,n,p,q,h,j,v,m)},
ad9:function ad9(d,e){this.a=d
this.b=e},
awM:function awM(d,e){this.a=d
this.b=e},
QA:function QA(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.r=d
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.as=j
_.at=k
_.ax=l
_.c=m
_.d=n
_.e=o
_.a=p},
d7o:function d7o(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.cp$=d
_.al$=e
_.c=_.a=null},
hGc:function hGc(){},
hGd:function hGd(){},
hGe:function hGe(){},
hGf:function hGf(){},
hGg:function hGg(){},
hGh:function hGh(){},
hGi:function hGi(){},
hGj:function hGj(){},
nED(){var x=new Float64Array(4)
x[3]=1
return new A.a_7(x)},
a_7:function a_7(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[233]
A=a.updateHolder(c[184],A)
E=c[216]
A.ad9.prototype={
kf(d){var x=B.FK(this.a,this.b,d)
x.toString
return x}}
A.awM.prototype={
kf(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.yZ(new Float64Array(3)),a3=new B.yZ(new Float64Array(3)),a4=A.nED(),a5=A.nED(),a6=new B.yZ(new Float64Array(3)),a7=new B.yZ(new Float64Array(3))
this.a.beh(a2,a4,a6)
this.b.beh(a3,a5,a7)
x=1-a8
w=a2.r2(x).av(0,a3.r2(a8))
v=a4.r2(x).av(0,a5.r2(a8))
u=new Float64Array(4)
t=new A.a_7(u)
t.hL(v)
t.n6()
s=a6.r2(x).av(0,a7.r2(a8))
x=new Float64Array(16)
v=new B.e1(x)
r=u[0]
q=u[1]
p=u[2]
o=u[3]
n=r+r
m=q+q
l=p+p
k=r*n
j=r*m
i=r*l
h=q*m
g=q*l
f=p*l
e=o*n
d=o*m
a0=o*l
a1=w.a
x[0]=1-(h+f)
x[1]=j+a0
x[2]=i-d
x[3]=0
x[4]=j-a0
x[5]=1-(k+f)
x[6]=g+e
x[7]=0
x[8]=i+d
x[9]=g-e
x[10]=1-(k+h)
x[11]=0
x[12]=a1[0]
x[13]=a1[1]
x[14]=a1[2]
x[15]=1
x=s.a
v.o1(x[0],x[1],x[2],1)
return v}}
A.QA.prototype={
p(){return new A.d7o(null,null)}}
A.d7o.prototype={
mI(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.hGc()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.hGd()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.hGe()))
v.db=w.a(d.$3(v.db,v.a.z,new A.hGf()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.hGg()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.hGh()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.hGi()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.hGj()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gjp(),n=q.CW
n=n==null?p:n.bu(o.gt())
x=q.cx
x=x==null?p:x.bu(o.gt())
w=q.cy
w=w==null?p:w.bu(o.gt())
v=q.db
v=v==null?p:v.bu(o.gt())
u=q.dx
u=u==null?p:u.bu(o.gt())
t=q.dy
t=t==null?p:t.bu(o.gt())
s=q.fr
s=s==null?p:s.bu(o.gt())
r=q.fx
r=r==null?p:r.bu(o.gt())
return B.b1(n,q.a.r,C.C,p,u,w,v,p,p,t,x,s,r,p)}}
A.a_7.prototype={
hL(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.ec(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bna(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.ec(r)
r[3]=x*0.5
x=0.5/x
r[0]=(s[5]-s[7])*x
r[1]=(s[6]-s[2])*x
r[2]=(s[1]-s[3])*x}else{if(r<q)w=q<p?2:1
else w=r<p?2:0
v=(w+1)%3
u=(w+2)%3
r=w*3
q=v*3
p=u*3
x=Math.sqrt(s[r+w]-s[q+v]-s[p+u]+1)
t=this.a
t.$flags&2&&B.ec(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
n6(){var x,w,v,u=Math.sqrt(this.ga1Q())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.ec(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
ga1Q(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gaf(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
r2(d){var x=new Float64Array(4),w=new A.a_7(x)
w.hL(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bo(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcLl(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bo(g,a4)
x=C.i.bo(d,a1)
w=C.i.bo(e,a2)
v=C.i.bo(f,a3)
u=C.i.bo(g,a3)
t=C.i.bo(e,a1)
s=C.i.bo(f,a4)
r=C.i.bo(d,a2)
q=C.i.bo(g,a2)
p=C.i.bo(f,a1)
o=C.i.bo(d,a3)
n=C.i.bo(e,a4)
m=C.i.bo(g,a1)
l=C.i.bo(d,a4)
k=C.i.bo(e,a3)
j=C.i.bo(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.a_7(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a_7){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga7(d){return B.d1(this.a)},
av(d,e){var x,w=new Float64Array(4),v=new A.a_7(w)
v.hL(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b9(d,e){var x,w=new Float64Array(4),v=new A.a_7(w)
v.hL(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
v(d,e){return this.a[e]},
a0(d,e,f){var x=this.a
x.$flags&2&&B.ec(x)
x[e]=f},
N(d){var x=this.a
return B.aC(x[0])+", "+B.aC(x[1])+", "+B.aC(x[2])+" @ "+B.aC(x[3])}}
var z=a.updateTypes(["CL(@)","KD(@)","ad9(@)","awM(@)"])
A.hGc.prototype={
$1(d){return new E.CL(y.k.a(d),null)},
$S:z+0}
A.hGd.prototype={
$1(d){return new D.KD(y.m.a(d),null)},
$S:z+1}
A.hGe.prototype={
$1(d){return new B.G0(y.r.a(d),null)},
$S:372}
A.hGf.prototype={
$1(d){return new B.G0(y.r.a(d),null)},
$S:372}
A.hGg.prototype={
$1(d){return new A.ad9(y.a.a(d),null)},
$S:z+2}
A.hGh.prototype={
$1(d){return new D.KD(y.m.a(d),null)},
$S:z+1}
A.hGi.prototype={
$1(d){return new A.awM(y.E.a(d),null)},
$S:z+3}
A.hGj.prototype={
$1(d){return new E.CL(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bk,[A.ad9,A.awM])
w(A.QA,B.tP)
w(A.d7o,B.tG)
x(B.d6,[A.hGc,A.hGd,A.hGe,A.hGf,A.hGg,A.hGh,A.hGi,A.hGj])
w(A.a_7,B.a8)})()
B.cy(b.typeUniverse,JSON.parse('{"ad9":{"bk":["D"],"bK":["D"],"bK.T":"D","bk.T":"D"},"awM":{"bk":["e1"],"bK":["e1"],"bK.T":"e1","bk.T":"e1"},"QA":{"k":[],"b":[]},"d7o":{"m":["QA"]}}'))
var y=(function rtii(){var x=B.L
return{k:x("ms"),a:x("D"),r:x("jI"),m:x("h3"),E:x("e1"),b:x("CL?"),e:x("ad9?"),d:x("G0?"),f:x("KD?"),w:x("awM?")}})()};
(a=>{a["DHzKExMTm+uTL0R3WdvW+nmY9PE="]=a.current})($__dart_deferred_initializers__);