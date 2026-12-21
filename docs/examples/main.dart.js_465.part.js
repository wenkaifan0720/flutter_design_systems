((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
hJ(d,e,f,g,h){return new A.bcR(f,h,g,e,d,null)},
oYJ(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.K;;x=t){v={}
if(x instanceof E.CO){u=x.gVG()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cy(r+B.b2(d).N(0)+"#"+B.dd(d)))
v=new B.z(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.eb(new A.kjs(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cy(r+B.b2(d).N(0)+"#"+B.dd(d)))
return new B.z(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e6){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
odV(d,e,f){var x
switch(d.a){case 0:x=C.oZ
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.oZ
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.oZ
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.oZ
break
default:x=null}return x},
bcR:function bcR(d,e,f,g,h,i){var _=this
_.e=d
_.r=e
_.x=f
_.y=g
_.c=h
_.a=i},
Wz:function Wz(d,e,f){this.du$=d
this.ad$=e
this.a=f},
bqi:function bqi(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.L=d
_.Y=e
_.U=f
_.ah=g
_.am=h
_.aC=i
_.aJ=j
_.b3=k
_.cs$=l
_.a_$=m
_.bb$=n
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
kjt:function kjt(){},
kjs:function kjs(d){this.a=d},
kju:function kju(){},
kjw:function kjw(){},
kjv:function kjv(){},
kjy:function kjy(){},
kjx:function kjx(){},
jup:function jup(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dTE:function dTE(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cj0:function cj0(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
ewG:function ewG(){},
ewH:function ewH(){}},D
B=c[0]
C=c[2]
E=c[330]
A=a.updateHolder(c[305],A)
D=c[369]
A.bcR.prototype={
aL(d){var x=this,w=B.dw(d)
w=new A.bqi(x.e,D.L,x.r,D.L,x.x,x.y,w,C.c,0,null,null,new B.bg(),B.aU())
w.aK()
w.D(0,null)
return w},
aZ(d,e){var x,w=this
y.l.a(e)
e.shr(w.e)
e.siT(D.L)
e.sou(w.r)
e.saHs(D.L)
e.sHk(w.x)
e.saCh(w.y)
x=B.dw(d)
e.sbW(x)
e.saId(C.c)}}
A.Wz.prototype={}
A.bqi.prototype={
shr(d){if(this.L===d)return
this.L=d
this.af()},
siT(d){if(this.Y===d)return
this.Y=d
this.af()},
sou(d){if(this.U===d)return
this.U=d
this.af()},
saHs(d){if(this.ah===d)return
this.ah=d
this.af()},
sHk(d){if(this.am===d)return
this.am=d
this.af()},
saCh(d){if(this.aC===d)return
this.aC=d
this.af()},
sbW(d){if(this.aJ==d)return
this.aJ=d
this.af()},
saId(d){if(this.b3===d)return
this.b3=d
this.af()},
gapu(){switch(this.L.a){case 0:var x=this.aJ===C.E
break
case 1:x=this.b3===C.jA
break
default:x=null}return x},
gapt(){switch(this.L.a){case 0:var x=this.b3===C.jA
break
case 1:x=this.aJ===C.E
break
default:x=null}return x},
eu(d){if(!(d.b instanceof A.Wz))d.b=new A.Wz(null,null,C.K)},
cgB(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.L.a){case 0:x=new B.db([o,m,n,l])
break
case 1:x=new B.db([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.kjt()
s=x.$1(p.gapu()?v:w)
r=x.$1(p.gapu()?w:v)
q=x.$1(p.gapt()?t:u)
return new B.db([s,r,q,x.$1(p.gapt()?u:t)])},
bPX(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.CO){w=x.A$
if(w==null)break
v=w.gc4()
u=C.aE.dW(w.dy,e,v)
t=y.b.a(f.ba(0,u))
s=x.a8.a2(x.al).mK(t)
v=s.a
r=s.b
return new B.z(v,r,v+u.a,r+u.b)}if(!(x instanceof B.kF)||x.A$==null)break
v=x.A$
v.toString}return new B.z(0,0,0+f.a,0+f.b)},
aYo(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.L===C.x,i=j?new B.B(0,a2.b,0,1/0):new B.B(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cj0(B.a([],f)),d=k.a_$,a0=B.an(k).l("ax.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cgB(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.U
q=C.d.gb4(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cj0(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.U
q=C.d.gb4(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.dTE(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.F)(g),++p)g[p].cOI(k.aC)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.am-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.jup(g,o,a2.aE(j?new B.D(n,m):new B.D(m,n)),m)},
c8(d){return this.aYo(d,this.gbPW(),new A.kju()).c},
b_(d){var x
switch(this.L.a){case 0:x=this.aP1(new A.kjw())
break
case 1:x=this.c8(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
aS(d){var x
switch(this.L.a){case 0:x=this.c8(D.cb).a
break
case 1:x=this.c8(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
aQ(d){var x
switch(this.L.a){case 0:x=this.c8(new B.B(0,d,0,1/0)).b
break
case 1:x=this.aP1(new A.kjv())
break
default:x=null}return x},
aW(d){var x
switch(this.L.a){case 0:x=this.c8(new B.B(0,d,0,1/0)).b
break
case 1:x=this.c8(D.cb).b
break
default:x=null}return x},
aP1(d){var x,w=this.a_$,v=B.an(this).l("ax.1"),u=0
while(w!=null){u=Math.max(u,B.fa(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hV(d){return this.v2(d)},
by(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aYo(y.a.a(B.P.prototype.ga6.call(a5)),new A.kjx(),new A.kjy())
a5.fy=a6.c
x=a5.L===C.x
w=x?a5.gM().a:a5.gM().b
v=x?a5.gM().b:a5.gM().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.odV(a5.ah,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.odV(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gapu()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gapt()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cP(d,e){return this.hO(d,e)},
J(d,e){return this.hB(d,e)}}
A.jup.prototype={}
A.dTE.prototype={}
A.cj0.prototype={
cOI(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.ewG.prototype={
aV(d){var x,w,v
this.dM(d)
x=this.a_$
for(w=y.B;x!=null;){x.aV(d)
v=x.b
v.toString
x=w.a(v).ad$}},
az(){var x,w,v
this.dN()
x=this.a_$
for(w=y.B;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.ewH.prototype={}
var z=a.updateTypes(["t(t)","z(I,B,D)"])
A.kjt.prototype={
$1(d){return Math.max(0,d)},
$S:5}
A.kjs.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:35}
A.kju.prototype={
$2(d,e){return d.a0(C.aE,e,d.gc4())},
$S:44}
A.kjw.prototype={
$1(d){return d.a0(C.aT,1/0,d.gb1())},
$S:30}
A.kjv.prototype={
$1(d){return d.a0(C.bd,1/0,d.gbd())},
$S:30}
A.kjy.prototype={
$2(d,e){d.bk(e,!0)
return d.gM()},
$S:44}
A.kjx.prototype={
$3(d,e,f){return A.oYJ(d)},
$S:1663};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bqi.prototype,"gbPW",0,3,null,["$3"],["bPX"],1,0,0)
w(v,"gb1","b_",0)
w(v,"gaA","aS",0)
w(v,"gbd","aQ",0)
w(v,"gb9","aW",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bcR,B.dn)
v(A.Wz,B.dJ)
v(A.ewG,B.I)
v(A.ewH,A.ewG)
v(A.bqi,A.ewH)
u(B.dc,[A.kjt,A.kjs,A.kjw,A.kjv,A.kjx])
u(B.dX,[A.kju,A.kjy])
u(B.a8,[A.jup,A.dTE,A.cj0])
x(A.ewG,B.ax)
w(A.ewH,B.bk)})()
B.cF(b.typeUniverse,JSON.parse('{"bcR":{"dn":[],"aV":[],"b":[]},"Wz":{"dJ":["I"],"e6":[],"f6":["I"],"eO":[]},"bqi":{"bk":["I","Wz"],"I":[],"ax":["I","Wz"],"P":[],"aY":[],"ax.1":"Wz","bk.1":"Wz","bk.0":"I","ax.0":"I"}}'))
var y={a:B.L("B"),v:B.L("o<dTE>"),o:B.L("o<cj0>"),h:B.L("o<t>"),b:B.L("p"),B:B.L("Wz"),l:B.L("bqi")}};
(a=>{a["dUEPi2F4hVxGpYBylZw46Btv/4o="]=a.current})($__dart_deferred_initializers__);