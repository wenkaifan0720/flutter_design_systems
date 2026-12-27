((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
jM(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){var x,w,v=null
if(j==null)x=g!=null?new B.ai(g,v,v,v,v,v,v,C.Y):v
else x=j
if(s!=null||m!=null){w=h==null?v:h.Os(m,s)
if(w==null)w=B.dA(m,s)}else w=h
return new A.Ph(e,d,p,x,l,w,o,q,r,f,i,k,v,n)},
azg:function azg(d,e){this.a=d
this.b=e},
b_R:function b_R(d,e){this.a=d
this.b=e},
Ph:function Ph(d,e,f,g,h,i,j,k,l,m,n,o,p,q){var _=this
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
exZ:function exZ(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.c5$=d
_.aj$=e
_.c=_.a=null},
kww:function kww(){},
kwx:function kwx(){},
kwy:function kwy(){},
kwz:function kwz(){},
kwA:function kwA(){},
kwB:function kwB(){},
kwC:function kwC(){},
kwD:function kwD(){},
uRC(){var x=new Float64Array(4)
x[3]=1
return new A.afT(x)},
afT:function afT(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[347],A)
D=c[357]
E=c[368]
A.azg.prototype={
ms(d){var x=B.Pu(this.a,this.b,d)
x.toString
return x}}
A.b_R.prototype={
ms(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.G3(new Float64Array(3)),a3=new B.G3(new Float64Array(3)),a4=A.uRC(),a5=A.uRC(),a6=new B.G3(new Float64Array(3)),a7=new B.G3(new Float64Array(3))
this.a.bUM(a2,a4,a6)
this.b.bUM(a3,a5,a7)
x=1-a8
w=a2.vP(x).aA(0,a3.vP(a8))
v=a4.vP(x).aA(0,a5.vP(a8))
u=new Float64Array(4)
t=new A.afT(u)
t.jo(v)
t.pV()
s=a6.vP(x).aA(0,a7.vP(a8))
x=new Float64Array(16)
v=new B.eS(x)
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
v.ki(x[0],x[1],x[2],1)
return v}}
A.Ph.prototype={
p(){return new A.exZ(null,null)}}
A.exZ.prototype={
qn(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.kww()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.kwx()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.kwy()))
v.db=w.a(d.$3(v.db,v.a.z,new A.kwz()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.kwA()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.kwB()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.kwC()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.kwD()))},
h(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.glD(),l=o.CW
l=l==null?n:l.bG(m.gq())
x=o.cx
x=x==null?n:x.bG(m.gq())
w=o.cy
w=w==null?n:w.bG(m.gq())
v=o.db
v=v==null?n:v.bG(m.gq())
u=o.dx
u=u==null?n:u.bG(m.gq())
t=o.dy
t=t==null?n:t.bG(m.gq())
s=o.fr
s=s==null?n:s.bG(m.gq())
r=o.fx
r=r==null?n:r.bG(m.gq())
q=o.a
p=q.ay
return B.bm(l,q.r,p,n,u,w,v,n,n,t,x,s,r,n)}}
A.afT.prototype={
jo(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.dZ(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
c4z(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.dZ(r)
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
t.$flags&2&&B.dZ(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
pV(){var x,w,v,u=Math.sqrt(this.gagJ())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.dZ(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gagJ(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gad(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
vP(d){var x=new Float64Array(4),w=new A.afT(x)
w.jo(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
ba(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.ge24(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.ba(g,a4)
x=C.i.ba(d,a1)
w=C.i.ba(e,a2)
v=C.i.ba(f,a3)
u=C.i.ba(g,a3)
t=C.i.ba(e,a1)
s=C.i.ba(f,a4)
r=C.i.ba(d,a2)
q=C.i.ba(g,a2)
p=C.i.ba(f,a1)
o=C.i.ba(d,a3)
n=C.i.ba(e,a4)
m=C.i.ba(g,a1)
l=C.i.ba(d,a4)
k=C.i.ba(e,a3)
j=C.i.ba(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.afT(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.afT){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
gaa(d){return B.dx(this.a)},
aA(d,e){var x,w=new Float64Array(4),v=new A.afT(w)
v.jo(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
bd(d,e){var x,w=new Float64Array(4),v=new A.afT(w)
v.jo(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
v(d,e){return this.a[e]},
a2(d,e,f){var x=this.a
x.$flags&2&&B.dZ(x)
x[e]=f},
W(d){var x=this.a
return B.aR(x[0])+", "+B.aR(x[1])+", "+B.aR(x[2])+" @ "+B.aR(x[3])}}
var z=a.updateTypes(["KU(@)","VW(@)","azg(@)","b_R(@)"])
A.kww.prototype={
$1(d){return new D.KU(y.k.a(d),null)},
$S:z+0}
A.kwx.prototype={
$1(d){return new E.VW(y.m.a(d),null)},
$S:z+1}
A.kwy.prototype={
$1(d){return new B.PQ(y.r.a(d),null)},
$S:483}
A.kwz.prototype={
$1(d){return new B.PQ(y.r.a(d),null)},
$S:483}
A.kwA.prototype={
$1(d){return new A.azg(y.a.a(d),null)},
$S:z+2}
A.kwB.prototype={
$1(d){return new E.VW(y.m.a(d),null)},
$S:z+1}
A.kwC.prototype={
$1(d){return new A.b_R(y.E.a(d),null)},
$S:z+3}
A.kwD.prototype={
$1(d){return new D.KU(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bt,[A.azg,A.b_R])
w(A.Ph,B.zn)
w(A.exZ,B.zP)
x(B.dp,[A.kww,A.kwx,A.kwy,A.kwz,A.kwA,A.kwB,A.kwC,A.kwD])
w(A.afT,B.ag)})()
B.cB(b.typeUniverse,JSON.parse('{"azg":{"bt":["A"],"c8":["A"],"bt.T":"A","c8.T":"A"},"b_R":{"bt":["eS"],"c8":["eS"],"bt.T":"eS","c8.T":"eS"},"Ph":{"k":[],"b":[]},"exZ":{"m":["Ph"]}}'))
var y=(function rtii(){var x=B.Q
return{k:x("p8"),a:x("A"),r:x("jE"),m:x("fy"),E:x("eS"),b:x("KU?"),e:x("azg?"),d:x("PQ?"),f:x("VW?"),w:x("b_R?")}})()};
(a=>{a["Ucdr4Hm7PzbHByLNrhYyz/+sWIw="]=a.current})($__dart_deferred_initializers__);