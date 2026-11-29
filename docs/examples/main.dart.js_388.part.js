((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
h6(d,e,f,g){return new A.bPZ(g,f,e,d,null)},
jzY(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.M;;x=t){v={}
if(x instanceof F.rP){u=x.gH7()
if(u==null){v=d.fy
if(v==null)v=B.O(B.bD(r+B.aJ(d).E(0)+"#"+B.cc(d)))
v=new B.E(0,0,0+v.a,0+v.b)}else v=u.ct(w)
return v}v.a=null
v.b=0
x.d9(new A.dW6(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.O(B.bD(r+B.aJ(d).E(0)+"#"+B.cc(d)))
return new B.E(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.dA){v=s.a
w=new B.t(w.a+v.a,w.b+v.b)}}},
j56(d,e,f){var x
switch(d.a){case 0:x=C.uk
break
case 1:x=new B.A(e,0)
break
case 2:x=new B.A(e/2,0)
break
case 3:x=f>1?new B.A(0,e/(f-1)):C.uk
break
case 4:if(f>0){x=e/f
x=new B.A(x/2,x)}else x=C.uk
break
case 5:if(f>0){x=e/(f+1)
x=new B.A(x,x)}else x=C.uk
break
default:x=null}return x},
bPZ:function bPZ(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
EJ:function EJ(d,e,f){this.dr$=d
this.a6$=e
this.a=f},
aYk:function aYk(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.C=d
_.S=e
_.a4=f
_.ad=g
_.aj=h
_.aG=i
_.aD=j
_.M=k
_.c2$=l
_.X$=m
_.bl$=n
_.dy=o
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=p
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
dW7:function dW7(){},
dW6:function dW6(d){this.a=d},
dW8:function dW8(){},
dWa:function dWa(){},
dW9:function dW9(){},
dWc:function dWc(){},
dWb:function dWb(){},
fkX:function fkX(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
crw:function crw(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
bhK:function bhK(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
cwl:function cwl(){},
cwm:function cwm(){}},F,D
B=c[0]
C=c[2]
E=c[488]
A=a.updateHolder(c[274],A)
F=c[278]
D=c[303]
A.bPZ.prototype={
aA(d){var x=B.cP(d)
x=new A.aYk(C.J,D.Z,this.r,D.Z,this.x,this.y,x,C.e,0,null,null,new B.aZ(),B.aO())
x.az()
x.D(0,null)
return x},
aI(d,e){var x
e.sha(C.J)
e.sk6(D.Z)
e.sor(this.r)
e.saqi(D.Z)
e.sIc(this.x)
e.salV(this.y)
x=B.cP(d)
e.sbG(x)
e.saqU(C.e)}}
A.EJ.prototype={}
A.aYk.prototype={
sha(d){if(this.C===d)return
this.C=d
this.a5()},
sk6(d){if(this.S===d)return
this.S=d
this.a5()},
sor(d){if(this.a4===d)return
this.a4=d
this.a5()},
saqi(d){if(this.ad===d)return
this.ad=d
this.a5()},
sIc(d){if(this.aj===d)return
this.aj=d
this.a5()},
salV(d){if(this.aG===d)return
this.aG=d
this.a5()},
sbG(d){if(this.aD==d)return
this.aD=d
this.a5()},
saqU(d){if(this.M===d)return
this.M=d
this.a5()},
gabU(){switch(this.C.a){case 0:var x=this.aD===C.F
break
case 1:x=this.M===C.kn
break
default:x=null}return x},
gabT(){switch(this.C.a){case 0:var x=this.M===C.kn
break
case 1:x=this.aD===C.F
break
default:x=null}return x},
eI(d){if(!(d.b instanceof A.EJ))d.b=new A.EJ(null,null,C.M)},
bHt(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.C.a){case 0:x=new B.dW([o,m,n,l])
break
case 1:x=new B.dW([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.dW7()
s=x.$1(p.gabU()?v:w)
r=x.$1(p.gabU()?w:v)
q=x.$1(p.gabT()?t:u)
return new B.dW([s,r,q,x.$1(p.gabT()?u:t)])},
bki(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof F.rP){w=x.G$
if(w==null)break
v=w.gc6()
u=C.au.da(w.dy,e,v)
t=y.b.a(f.aV(0,u))
s=x.a9.N(x.ap).kf(t)
v=s.a
r=s.b
return new B.E(v,r,v+u.a,r+u.b)}if(!(x instanceof B.iU)||x.G$==null)break
v=x.G$
v.toString}return new B.E(0,0,0+f.a,0+f.b)},
aDR(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.C===C.J,i=j?new B.y(0,a2.b,0,1/0):new B.y(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.B),f=y.v,e=new A.bhK(B.a([],f)),d=k.X$,a0=B.a0(k).k("al.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.bHt(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.a4
q=C.c.gb6(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.bhK(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.a4
q=C.c.gb6(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.crw(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).a6$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.F)(g),++p)g[p].c4Y(k.aG)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.aj-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.fkX(g,o,a2.aR(j?new B.I(n,m):new B.I(m,n)),m)},
bU(d){return this.aDR(d,this.gbkh(),new A.dW8()).c},
aU(d){var x
switch(this.C.a){case 0:x=this.awJ(new A.dWa())
break
case 1:x=this.bU(new B.y(0,1/0,0,d)).a
break
default:x=null}return x},
aJ(d){var x
switch(this.C.a){case 0:x=this.bU(E.ey).a
break
case 1:x=this.bU(new B.y(0,1/0,0,d)).a
break
default:x=null}return x},
aH(d){var x
switch(this.C.a){case 0:x=this.bU(new B.y(0,d,0,1/0)).b
break
case 1:x=this.awJ(new A.dW9())
break
default:x=null}return x},
aK(d){var x
switch(this.C.a){case 0:x=this.bU(new B.y(0,d,0,1/0)).b
break
case 1:x=this.bU(E.ey).b
break
default:x=null}return x},
awJ(d){var x,w=this.X$,v=B.a0(this).k("al.1"),u=0
while(w!=null){u=Math.max(u,B.eI(d.$1(w)))
x=w.b
x.toString
w=v.a(x).a6$}return u},
hU(d){return this.tl(d)},
bs(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aDR(y.a.a(B.H.prototype.gY.call(a5)),new A.dWb(),new A.dWc())
a5.fy=a6.c
x=a5.C===C.J
w=x?a5.gF().a:a5.gF().b
v=x?a5.gF().b:a5.gF().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.j56(a5.ad,u,t.length)
r=s.a
q=s.b
for(p=y.x,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.S
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.j56(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gabU()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gabT()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.t(a2,a4):new B.t(a4,a2)
d+=a1.b}n+=l.c}},
cL(d,e){return this.hA(d,e)},
R(d,e){return this.hq(d,e)}}
A.fkX.prototype={}
A.crw.prototype={}
A.bhK.prototype={
c4Y(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
for(x=l.a,w=x.length,v=d.a,u=1/0,t=1/0,s=0;s<w;++s){r=x[s]
q=l.c
p=r.c
o=q-p
switch(v){case 0:n=0
break
case 1:n=o
break
case 2:n=o/2
break
default:n=null}r.f=n
m=r.d.a
u=Math.min(u,n+m[2])
t=Math.min(t,q-n-p+m[3])}l.d=isFinite(u)?u:0
l.e=isFinite(t)?t:0}}
A.cwl.prototype={
aE(d){var x,w,v
this.dG(d)
x=this.X$
for(w=y.x;x!=null;){x.aE(d)
v=x.b
v.toString
x=w.a(v).a6$}},
an(){var x,w,v
this.dz()
x=this.X$
for(w=y.x;x!=null;){x.an()
v=x.b
v.toString
x=w.a(v).a6$}}}
A.cwm.prototype={}
var z=a.updateTypes(["q(q)","E(w,y,I)"])
A.dW7.prototype={
$1(d){return Math.max(0,d)},
$S:5}
A.dW6.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:23}
A.dW8.prototype={
$2(d,e){return d.a_(C.au,e,d.gc6())},
$S:40}
A.dWa.prototype={
$1(d){return d.a_(C.aV,1/0,d.gb4())},
$S:34}
A.dW9.prototype={
$1(d){return d.a_(C.b7,1/0,d.gbd())},
$S:34}
A.dWc.prototype={
$2(d,e){d.bj(e,!0)
return d.gF()},
$S:40}
A.dWb.prototype={
$3(d,e,f){return A.jzY(d)},
$S:1371};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.aYk.prototype,"gbkh",0,3,null,["$3"],["bki"],1,0,0)
w(v,"gb4","aU",0)
w(v,"gaw","aJ",0)
w(v,"gbd","aH",0)
w(v,"gb8","aK",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bPZ,B.db)
v(A.EJ,B.dv)
v(A.cwl,B.w)
v(A.cwm,A.cwl)
v(A.aYk,A.cwm)
u(B.cj,[A.dW7,A.dW6,A.dWa,A.dW9,A.dWb])
u(B.d9,[A.dW8,A.dWc])
u(B.a_,[A.fkX,A.crw,A.bhK])
x(A.cwl,B.al)
w(A.cwm,B.ba)})()
B.bO(b.typeUniverse,JSON.parse('{"EJ":{"dv":["w"],"dA":[],"eB":["w"],"ea":[]},"bPZ":{"db":[],"aQ":[],"b":[]},"aYk":{"ba":["w","EJ"],"w":[],"al":["w","EJ"],"H":[],"aU":[],"al.1":"EJ","ba.1":"EJ","ba.0":"w","al.0":"w"}}'))
var y={a:B.G("y"),x:B.G("EJ"),v:B.G("o<crw>"),B:B.G("o<bhK>"),h:B.G("o<q>"),b:B.G("t")}};
(a=>{a["VSw9itXncwktlCyAvoOfR1l2vTA="]=a.current})($__dart_deferred_initializers__);