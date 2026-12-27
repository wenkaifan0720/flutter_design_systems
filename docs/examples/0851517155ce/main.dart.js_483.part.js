((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
lk(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.au(f,v,v,v,v,v,v,C.Y):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.Mq(l,r)
if(w==null)w=B.ds(l,r)}else w=g
return new A.Rg(e,d,o,x,k,w,n,p,q,h,j,v,m)},
asz:function asz(d,e){this.a=d
this.b=e},
aQ1:function aQ1(d,e){this.a=d
this.b=e},
Rg:function Rg(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
dVG:function dVG(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.c6$=d
_.al$=e
_.c=_.a=null},
jbU:function jbU(){},
jbV:function jbV(){},
jbW:function jbW(){},
jbX:function jbX(){},
jbY:function jbY(){},
jbZ:function jbZ(){},
jc_:function jc_(){},
jc0:function jc0(){},
r95(){var x=new Float64Array(4)
x[3]=1
return new A.aaB(x)},
aaB:function aaB(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[318],A)
D=c[329]
E=c[342]
A.asz.prototype={
lN(d){var x=B.M6(this.a,this.b,d)
x.toString
return x}}
A.aQ1.prototype={
lN(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.Di(new Float64Array(3)),a3=new B.Di(new Float64Array(3)),a4=A.r95(),a5=A.r95(),a6=new B.Di(new Float64Array(3)),a7=new B.Di(new Float64Array(3))
this.a.bHL(a2,a4,a6)
this.b.bHL(a3,a5,a7)
x=1-a8
w=a2.vI(x).av(0,a3.vI(a8))
v=a4.vI(x).av(0,a5.vI(a8))
u=new Float64Array(4)
t=new A.aaB(u)
t.iO(v)
t.oU()
s=a6.vI(x).av(0,a7.vI(a8))
x=new Float64Array(16)
v=new B.eh(x)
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
v.n7(x[0],x[1],x[2],1)
return v}}
A.Rg.prototype={
p(){return new A.dVG(null,null)}}
A.dVG.prototype={
oT(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.jbU()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.jbV()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.jbW()))
v.db=w.a(d.$3(v.db,v.a.z,new A.jbX()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.jbY()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.jbZ()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.jc_()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.jc0()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gkK(),n=q.CW
n=n==null?p:n.bB(o.gt())
x=q.cx
x=x==null?p:x.bB(o.gt())
w=q.cy
w=w==null?p:w.bB(o.gt())
v=q.db
v=v==null?p:v.bB(o.gt())
u=q.dx
u=u==null?p:u.bB(o.gt())
t=q.dy
t=t==null?p:t.bB(o.gt())
s=q.fr
s=s==null?p:s.bB(o.gt())
r=q.fx
r=r==null?p:r.bB(o.gt())
return B.bi(n,q.a.r,C.K,p,u,w,v,p,p,t,x,s,r,p)}}
A.aaB.prototype={
iO(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.dX(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bS9(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.dX(r)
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
t.$flags&2&&B.dX(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
oU(){var x,w,v,u=Math.sqrt(this.gacZ())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.dX(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gacZ(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gac(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
vI(d){var x=new Float64Array(4),w=new A.aaB(x)
w.iO(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bi(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gdCD(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.h.bi(g,a4)
x=C.h.bi(d,a1)
w=C.h.bi(e,a2)
v=C.h.bi(f,a3)
u=C.h.bi(g,a3)
t=C.h.bi(e,a1)
s=C.h.bi(f,a4)
r=C.h.bi(d,a2)
q=C.h.bi(g,a2)
p=C.h.bi(f,a1)
o=C.h.bi(d,a3)
n=C.h.bi(e,a4)
m=C.h.bi(g,a1)
l=C.h.bi(d,a4)
k=C.h.bi(e,a3)
j=C.h.bi(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.aaB(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.aaB){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga8(d){return B.di(this.a)},
av(d,e){var x,w=new Float64Array(4),v=new A.aaB(w)
v.iO(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
bc(d,e){var x,w=new Float64Array(4),v=new A.aaB(w)
v.iO(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
u(d,e){return this.a[e]},
a1(d,e,f){var x=this.a
x.$flags&2&&B.dX(x)
x[e]=f},
S(d){var x=this.a
return B.aN(x[0])+", "+B.aN(x[1])+", "+B.aN(x[2])+" @ "+B.aN(x[3])}}
var z=a.updateTypes(["I_(@)","S6(@)","asz(@)","aQ1(@)"])
A.jbU.prototype={
$1(d){return new D.I_(y.k.a(d),null)},
$S:z+0}
A.jbV.prototype={
$1(d){return new E.S6(y.m.a(d),null)},
$S:z+1}
A.jbW.prototype={
$1(d){return new B.Ms(y.r.a(d),null)},
$S:450}
A.jbX.prototype={
$1(d){return new B.Ms(y.r.a(d),null)},
$S:450}
A.jbY.prototype={
$1(d){return new A.asz(y.a.a(d),null)},
$S:z+2}
A.jbZ.prototype={
$1(d){return new E.S6(y.m.a(d),null)},
$S:z+1}
A.jc_.prototype={
$1(d){return new A.aQ1(y.E.a(d),null)},
$S:z+3}
A.jc0.prototype={
$1(d){return new D.I_(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bs,[A.asz,A.aQ1])
w(A.Rg,B.yk)
w(A.dVG,B.y9)
x(B.db,[A.jbU,A.jbV,A.jbW,A.jbX,A.jbY,A.jbZ,A.jc_,A.jc0])
w(A.aaB,B.ab)})()
B.cq(b.typeUniverse,JSON.parse('{"asz":{"bs":["D"],"c0":["D"],"bs.T":"D","c0.T":"D"},"aQ1":{"bs":["eh"],"c0":["eh"],"bs.T":"eh","c0.T":"eh"},"Rg":{"j":[],"b":[]},"dVG":{"l":["Rg"]}}'))
var y=(function rtii(){var x=B.M
return{k:x("ok"),a:x("D"),r:x("l_"),m:x("fy"),E:x("eh"),b:x("I_?"),e:x("asz?"),d:x("Ms?"),f:x("S6?"),w:x("aQ1?")}})()};
(a=>{a["4U94KhRiW6notukKfLvGKZKI2ZA="]=a.current})($__dart_deferred_initializers__);