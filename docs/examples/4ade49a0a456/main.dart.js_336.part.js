((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
iG(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){var x,w,v=null
if(j==null)x=g!=null?new B.ad(g,v,v,v,v,v,v,C.U):v
else x=j
if(s!=null||m!=null){w=h==null?v:h.Qs(m,s)
if(w==null)w=B.dY(m,s)}else w=h
return new A.Hw(e,d,p,x,l,w,o,q,r,f,i,k,v,n)},
aBr:function aBr(d,e){this.a=d
this.b=e},
b4_:function b4_(d,e){this.a=d
this.b=e},
Hw:function Hw(d,e,f,g,h,i,j,k,l,m,n,o,p,q){var _=this
_.r=d
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.as=j
_.at=k
_.ax=l
_.ay=m
_.c=n
_.d=o
_.e=p
_.a=q},
f_V:function f_V(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.c8$=d
_.ak$=e
_.c=_.a=null},
lye:function lye(){},
lyf:function lyf(){},
lyg:function lyg(){},
lyh:function lyh(){},
lyi:function lyi(){},
lyj:function lyj(){},
lyk:function lyk(){},
lyl:function lyl(){},
vKU(){var x=new Float64Array(4)
x[3]=1
return new A.afd(x)},
afd:function afd(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[371],A)
D=c[383]
E=c[386]
A.aBr.prototype={
mO(d){var x=B.P3(this.a,this.b,d)
x.toString
return x}}
A.b4_.prototype={
mO(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.FZ(new Float64Array(3)),a3=new B.FZ(new Float64Array(3)),a4=A.vKU(),a5=A.vKU(),a6=new B.FZ(new Float64Array(3)),a7=new B.FZ(new Float64Array(3))
this.a.c2c(a2,a4,a6)
this.b.c2c(a3,a5,a7)
x=1-a8
w=a2.xl(x).aE(0,a3.xl(a8))
v=a4.xl(x).aE(0,a5.xl(a8))
u=new Float64Array(4)
t=new A.afd(u)
t.jH(v)
t.tt()
s=a6.xl(x).aE(0,a7.xl(a8))
x=new Float64Array(16)
v=new B.f1(x)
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
v.kR(x[0],x[1],x[2],1)
return v}}
A.Hw.prototype={
p(){return new A.f_V(null,null)}}
A.f_V.prototype={
tE(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.lye()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.lyf()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.lyg()))
v.db=w.a(d.$3(v.db,v.a.z,new A.lyh()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.lyi()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.lyj()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.lyk()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.lyl()))},
h(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.gmg(),l=o.CW
l=l==null?n:l.bx(m.gq())
x=o.cx
x=x==null?n:x.bx(m.gq())
w=o.cy
w=w==null?n:w.bx(m.gq())
v=o.db
v=v==null?n:v.bx(m.gq())
u=o.dx
u=u==null?n:u.bx(m.gq())
t=o.dy
t=t==null?n:t.bx(m.gq())
s=o.fr
s=s==null?n:s.bx(m.gq())
r=o.fx
r=r==null?n:r.bx(m.gq())
q=o.a
p=q.ay
return B.bj(l,q.r,p,n,u,w,v,n,n,t,x,s,r,n)}}
A.afd.prototype={
jH(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.eo(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
ccb(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.eo(r)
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
t.$flags&2&&B.eo(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
tt(){var x,w,v,u=Math.sqrt(this.gajO())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.eo(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gajO(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gah(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
xl(d){var x=new Float64Array(4),w=new A.afd(x)
w.jH(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bb(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gedX(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bb(g,a4)
x=C.i.bb(d,a1)
w=C.i.bb(e,a2)
v=C.i.bb(f,a3)
u=C.i.bb(g,a3)
t=C.i.bb(e,a1)
s=C.i.bb(f,a4)
r=C.i.bb(d,a2)
q=C.i.bb(g,a2)
p=C.i.bb(f,a1)
o=C.i.bb(d,a3)
n=C.i.bb(e,a4)
m=C.i.bb(g,a1)
l=C.i.bb(d,a4)
k=C.i.bb(e,a3)
j=C.i.bb(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.afd(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.afd){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
gae(d){return B.dw(this.a)},
aE(d,e){var x,w=new Float64Array(4),v=new A.afd(w)
v.jH(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
be(d,e){var x,w=new Float64Array(4),v=new A.afd(w)
v.jH(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
t(d,e){return this.a[e]},
a_(d,e,f){var x=this.a
x.$flags&2&&B.eo(x)
x[e]=f},
Y(d){var x=this.a
return B.aS(x[0])+", "+B.aS(x[1])+", "+B.aS(x[2])+" @ "+B.aS(x[3])}}
var z=a.updateTypes(["KP(@)","Vy(@)","aBr(@)","b4_(@)"])
A.lye.prototype={
$1(d){return new D.KP(y.k.a(d),null)},
$S:z+0}
A.lyf.prototype={
$1(d){return new E.Vy(y.m.a(d),null)},
$S:z+1}
A.lyg.prototype={
$1(d){return new B.Pr(y.r.a(d),null)},
$S:508}
A.lyh.prototype={
$1(d){return new B.Pr(y.r.a(d),null)},
$S:508}
A.lyi.prototype={
$1(d){return new A.aBr(y.a.a(d),null)},
$S:z+2}
A.lyj.prototype={
$1(d){return new E.Vy(y.m.a(d),null)},
$S:z+1}
A.lyk.prototype={
$1(d){return new A.b4_(y.E.a(d),null)},
$S:z+3}
A.lyl.prototype={
$1(d){return new D.KP(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bd,[A.aBr,A.b4_])
w(A.Hw,B.zG)
w(A.f_V,B.A4)
x(B.ds,[A.lye,A.lyf,A.lyg,A.lyh,A.lyi,A.lyj,A.lyk,A.lyl])
w(A.afd,B.ah)})()
B.cL(b.typeUniverse,JSON.parse('{"aBr":{"bd":["C"],"c6":["C"],"bd.T":"C","c6.T":"C"},"b4_":{"bd":["f1"],"c6":["f1"],"bd.T":"f1","c6.T":"f1"},"Hw":{"j":[],"b":[]},"f_V":{"k":["Hw"]}}'))
var y=(function rtii(){var x=B.O
return{k:x("pM"),a:x("C"),r:x("k0"),m:x("fn"),E:x("f1"),b:x("KP?"),e:x("aBr?"),d:x("Pr?"),f:x("Vy?"),w:x("b4_?")}})()};
(a=>{a["AV2db1t9LSfFtNx/Z8O0nEQLASY="]=a.current})($__dart_deferred_initializers__);