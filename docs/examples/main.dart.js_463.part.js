((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
i4(d,e,f,g){return new A.cQh(g,f,e,d,null)},
o21(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.M;;x=t){v={}
if(x instanceof E.Ak){u=x.gTJ()
if(u==null){v=d.fy
if(v==null)v=B.M(B.cr(r+B.b_(d).N(0)+"#"+B.d8(d)))
v=new B.C(0,0,0+v.a,0+v.b)}else v=u.c5(w)
return v}v.a=null
v.b=0
x.e2(new A.jNZ(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.M(B.cr(r+B.b_(d).N(0)+"#"+B.d8(d)))
return new B.C(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e8){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
nk5(d,e,f){var x
switch(d.a){case 0:x=C.pj
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.pj
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.pj
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.pj
break
default:x=null}return x},
cQh:function cQh(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
TJ:function TJ(d,e,f){this.dH$=d
this.ae$=e
this.a=f},
biZ:function biZ(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.K=d
_.X=e
_.U=f
_.ah=g
_.am=h
_.aA=i
_.aG=j
_.b0=k
_.cw$=l
_.a0$=m
_.bz$=n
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
jO_:function jO_(){},
jNZ:function jNZ(d){this.a=d},
jO0:function jO0(){},
jO2:function jO2(){},
jO1:function jO1(){},
jO4:function jO4(){},
jO3:function jO3(){},
j0b:function j0b(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dH2:function dH2(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
c8C:function c8C(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
ehg:function ehg(){},
ehh:function ehh(){}},D
B=c[0]
C=c[2]
E=c[338]
A=a.updateHolder(c[301],A)
D=c[372]
A.cQh.prototype={
aJ(d){var x=B.dt(d)
x=new A.biZ(C.y,D.K,this.r,D.K,this.x,this.y,x,C.c,0,null,null,new B.be(),B.aS())
x.aI()
x.D(0,null)
return x},
aY(d,e){var x
y.l.a(e)
e.si2(C.y)
e.siB(D.K)
e.snV(this.r)
e.saDS(D.K)
e.sG0(this.x)
e.sayX(this.y)
x=B.dt(d)
e.sbV(x)
e.saEE(C.c)}}
A.TJ.prototype={}
A.biZ.prototype={
si2(d){if(this.K===d)return
this.K=d
this.af()},
siB(d){if(this.X===d)return
this.X=d
this.af()},
snV(d){if(this.U===d)return
this.U=d
this.af()},
saDS(d){if(this.ah===d)return
this.ah=d
this.af()},
sG0(d){if(this.am===d)return
this.am=d
this.af()},
sayX(d){if(this.aA===d)return
this.aA=d
this.af()},
sbV(d){if(this.aG==d)return
this.aG=d
this.af()},
saEE(d){if(this.b0===d)return
this.b0=d
this.af()},
gamv(){switch(this.K.a){case 0:var x=this.aG===C.D
break
case 1:x=this.b0===C.k0
break
default:x=null}return x},
gamu(){switch(this.K.a){case 0:var x=this.b0===C.k0
break
case 1:x=this.aG===C.D
break
default:x=null}return x},
eT(d){if(!(d.b instanceof A.TJ))d.b=new A.TJ(null,null,C.M)},
c8W(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.K.a){case 0:x=new B.dH([o,m,n,l])
break
case 1:x=new B.dH([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.jO_()
s=x.$1(p.gamv()?v:w)
r=x.$1(p.gamv()?w:v)
q=x.$1(p.gamu()?t:u)
return new B.dH([s,r,q,x.$1(p.gamu()?u:t)])},
bJ2(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.Ak){w=x.A$
if(w==null)break
v=w.gc2()
u=C.aD.dO(w.dy,e,v)
t=y.b.a(f.bd(0,u))
s=x.aa.Y(x.ak).md(t)
v=s.a
r=s.b
return new B.C(v,r,v+u.a,r+u.b)}if(!(x instanceof B.k5)||x.A$==null)break
v=x.A$
v.toString}return new B.C(0,0,0+f.a,0+f.b)},
aUc(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.K===C.y,i=j?new B.E(0,a2.b,0,1/0):new B.E(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.c8C(B.a([],f)),d=k.a0$,a0=B.ai(k).l("ax.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.c8W(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.U
q=C.d.gb7(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.c8C(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.U
q=C.d.gb7(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.dH2(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ae$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.H)(g),++p)g[p].cDv(k.aA)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.am-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.j0b(g,o,a2.aF(j?new B.D(n,m):new B.D(m,n)),m)},
ce(d){return this.aUc(d,this.gbJ1(),new A.jO0()).c},
b2(d){var x
switch(this.K.a){case 0:x=this.aLc(new A.jO2())
break
case 1:x=this.ce(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aT(d){var x
switch(this.K.a){case 0:x=this.ce(D.cm).a
break
case 1:x=this.ce(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aR(d){var x
switch(this.K.a){case 0:x=this.ce(new B.E(0,d,0,1/0)).b
break
case 1:x=this.aLc(new A.jO1())
break
default:x=null}return x},
aW(d){var x
switch(this.K.a){case 0:x=this.ce(new B.E(0,d,0,1/0)).b
break
case 1:x=this.ce(D.cm).b
break
default:x=null}return x},
aLc(d){var x,w=this.a0$,v=B.ai(this).l("ax.1"),u=0
while(w!=null){u=Math.max(u,B.f9(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ae$}return u},
i9(d){return this.v2(d)},
bB(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aUc(y.a.a(B.O.prototype.ga5.call(a5)),new A.jO3(),new A.jO4())
a5.fy=a6.c
x=a5.K===C.y
w=x?a5.gL().a:a5.gL().b
v=x?a5.gL().b:a5.gL().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.nk5(a5.ah,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.X
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.nk5(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gamv()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gamu()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
cN(d,e){return this.hY(d,e)},
M(d,e){return this.hM(d,e)}}
A.j0b.prototype={}
A.dH2.prototype={}
A.c8C.prototype={
cDv(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.ehg.prototype={
aU(d){var x,w,v
this.dK(d)
x=this.a0$
for(w=y.B;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ae$}},
au(){var x,w,v
this.dL()
x=this.a0$
for(w=y.B;x!=null;){x.au()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.ehh.prototype={}
var z=a.updateTypes(["r(r)","C(I,E,D)"])
A.jO_.prototype={
$1(d){return Math.max(0,d)},
$S:5}
A.jNZ.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:34}
A.jO0.prototype={
$2(d,e){return d.a_(C.aD,e,d.gc2())},
$S:53}
A.jO2.prototype={
$1(d){return d.a_(C.aZ,1/0,d.gb5())},
$S:30}
A.jO1.prototype={
$1(d){return d.a_(C.bc,1/0,d.gbg())},
$S:30}
A.jO4.prototype={
$2(d,e){d.bn(e,!0)
return d.gL()},
$S:53}
A.jO3.prototype={
$3(d,e,f){return A.o21(d)},
$S:1596};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.biZ.prototype,"gbJ1",0,3,null,["$3"],["bJ2"],1,0,0)
w(v,"gb5","b2",0)
w(v,"gaC","aT",0)
w(v,"gbg","aR",0)
w(v,"gbc","aW",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.cQh,B.dg)
v(A.TJ,B.dM)
v(A.ehg,B.I)
v(A.ehh,A.ehg)
v(A.biZ,A.ehh)
u(B.da,[A.jO_,A.jNZ,A.jO2,A.jO1,A.jO3])
u(B.dW,[A.jO0,A.jO4])
u(B.a8,[A.j0b,A.dH2,A.c8C])
x(A.ehg,B.ax)
w(A.ehh,B.bj)})()
B.ct(b.typeUniverse,JSON.parse('{"TJ":{"dM":["I"],"e8":[],"f6":["I"],"eO":[]},"cQh":{"dg":[],"aT":[],"b":[]},"biZ":{"bj":["I","TJ"],"I":[],"ax":["I","TJ"],"O":[],"aZ":[],"ax.1":"TJ","bj.1":"TJ","bj.0":"I","ax.0":"I"}}'))
var y={a:B.L("E"),v:B.L("o<dH2>"),o:B.L("o<c8C>"),h:B.L("o<r>"),b:B.L("q"),B:B.L("TJ"),l:B.L("biZ")}};
(a=>{a["NDihU9mNZAV+/qhu8/xRmiN3UDw="]=a.current})($__dart_deferred_initializers__);