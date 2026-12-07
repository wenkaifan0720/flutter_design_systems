((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
kV(d,e,f,g,h,i,j,k,l,m,n,o){var x,w,v=null
if(i==null)x=f!=null?new B.ae(f,v,v,v,v,v,v,C.R):v
else x=i
if(o!=null||l!=null){w=g==null?v:g.DE(l,o)
if(w==null)w=B.dk(l,o)}else w=g
return new A.KA(e,d,n,x,k,w,h,j,v,m)},
a3B:function a3B(d,e){this.a=d
this.b=e},
ajf:function ajf(d,e){this.a=d
this.b=e},
KA:function KA(d,e,f,g,h,i,j,k,l,m){var _=this
_.r=d
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.c=j
_.d=k
_.e=l
_.a=m},
csz:function csz(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.cc$=d
_.ao$=e
_.c=_.a=null},
fcs:function fcs(){},
fct:function fct(){},
fcu:function fcu(){},
fcv:function fcv(){},
fcw:function fcw(){},
fcx:function fcx(){},
fcy:function fcy(){},
fcz:function fcz(){},
kP5(){var x=new Float64Array(4)
x[3]=1
return new A.ST(x)},
ST:function ST(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[213]
A=a.updateHolder(c[171],A)
E=c[185]
A.a3B.prototype={
j6(d){var x=B.Dd(this.a,this.b,d)
x.toString
return x}}
A.ajf.prototype={
j6(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.vn(new Float64Array(3)),a3=new B.vn(new Float64Array(3)),a4=A.kP5(),a5=A.kP5(),a6=new B.vn(new Float64Array(3)),a7=new B.vn(new Float64Array(3))
this.a.b1a(a2,a4,a6)
this.b.b1a(a3,a5,a7)
x=1-a8
w=a2.pn(x).aM(0,a3.pn(a8))
v=a4.pn(x).aM(0,a5.pn(a8))
u=new Float64Array(4)
t=new A.ST(u)
t.j3(v)
t.ml()
s=a6.pn(x).aM(0,a7.pn(a8))
x=new Float64Array(16)
v=new B.eY(x)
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
v.rU(x[0],x[1],x[2],1)
return v}}
A.KA.prototype={
p(){return new A.csz(null,null)}}
A.csz.prototype={
lA(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.fcs()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.fct()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.fcu()))
v.db=w.a(d.$3(v.db,v.a.z,new A.fcv()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.fcw()))
w=v.dy
v.a.toString
v.dy=x.a(d.$3(w,null,new A.fcx()))
w=v.fr
v.a.toString
v.fr=y.w.a(d.$3(w,null,new A.fcy()))
w=v.fx
v.a.toString
v.fx=u.a(d.$3(w,null,new A.fcz()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.giu(),n=q.CW
n=n==null?p:n.bq(o.gu())
x=q.cx
x=x==null?p:x.bq(o.gu())
w=q.cy
w=w==null?p:w.bq(o.gu())
v=q.db
v=v==null?p:v.bq(o.gu())
u=q.dx
u=u==null?p:u.bq(o.gu())
t=q.dy
t=t==null?p:t.bq(o.gu())
s=q.fr
s=s==null?p:s.bq(o.gu())
r=q.fx
r=r==null?p:r.bq(o.gu())
return B.b_(n,q.a.r,C.B,p,u,w,v,p,p,t,x,s,r,p)}}
A.ST.prototype={
j3(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.e0(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
b9o(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.e0(r)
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
t.$flags&2&&B.e0(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
ml(){var x,w,v,u=Math.sqrt(this.gXW())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.e0(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gXW(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gah(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
pn(d){var x=new Float64Array(4),w=new A.ST(x)
w.j3(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bj(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcoT(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bj(g,a4)
x=C.i.bj(d,a1)
w=C.i.bj(e,a2)
v=C.i.bj(f,a3)
u=C.i.bj(g,a3)
t=C.i.bj(e,a1)
s=C.i.bj(f,a4)
r=C.i.bj(d,a2)
q=C.i.bj(g,a2)
p=C.i.bj(f,a1)
o=C.i.bj(d,a3)
n=C.i.bj(e,a4)
m=C.i.bj(g,a1)
l=C.i.bj(d,a4)
k=C.i.bj(e,a3)
j=C.i.bj(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.ST(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.ST){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga3(d){return B.cG(this.a)},
aM(d,e){var x,w=new Float64Array(4),v=new A.ST(w)
v.j3(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.ST(w)
v.j3(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
t(d,e){return this.a[e]},
a_(d,e,f){var x=this.a
x.$flags&2&&B.e0(x)
x[e]=f},
I(d){var x=this.a
return B.ax(x[0])+", "+B.ax(x[1])+", "+B.ax(x[2])+" @ "+B.ax(x[3])}}
var z=a.updateTypes(["yE(@)","FA(@)","a3B(@)","ajf(@)"])
A.fcs.prototype={
$1(d){return new E.yE(y.k.a(d),null)},
$S:z+0}
A.fct.prototype={
$1(d){return new D.FA(y.m.a(d),null)},
$S:z+1}
A.fcu.prototype={
$1(d){return new B.BI(y.r.a(d),null)},
$S:326}
A.fcv.prototype={
$1(d){return new B.BI(y.r.a(d),null)},
$S:326}
A.fcw.prototype={
$1(d){return new A.a3B(y.a.a(d),null)},
$S:z+2}
A.fcx.prototype={
$1(d){return new D.FA(y.m.a(d),null)},
$S:z+1}
A.fcy.prototype={
$1(d){return new A.ajf(y.E.a(d),null)},
$S:z+3}
A.fcz.prototype={
$1(d){return new E.yE(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bf,[A.a3B,A.ajf])
w(A.KA,B.q9)
w(A.csz,B.q0)
x(B.cW,[A.fcs,A.fct,A.fcu,A.fcv,A.fcw,A.fcx,A.fcy,A.fcz])
w(A.ST,B.a_)})()
B.cm(b.typeUniverse,JSON.parse('{"a3B":{"bf":["E"],"bw":["E"],"bw.T":"E","bf.T":"E"},"ajf":{"bf":["eY"],"bw":["eY"],"bw.T":"eY","bf.T":"eY"},"KA":{"k":[],"b":[]},"csz":{"l":["KA"]}}'))
var y=(function rtii(){var x=B.K
return{k:x("kU"),a:x("E"),r:x("iA"),m:x("fb"),E:x("eY"),b:x("yE?"),e:x("a3B?"),d:x("BI?"),f:x("FA?"),w:x("ajf?")}})()};
(a=>{a["ECTPbKuMOXUW91G0vh5CbBZfkEk="]=a.current})($__dart_deferred_initializers__);