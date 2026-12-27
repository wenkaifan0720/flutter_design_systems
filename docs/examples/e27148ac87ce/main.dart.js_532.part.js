((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
i0(d,e,f,g,h,i){return new A.bVQ(g,d,i,h,f,e,null)},
w3q(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.L;;x=t){v={}
if(x instanceof E.Hd){u=x.gYB()
if(u==null){v=d.fy
if(v==null)v=B.P(B.cA(r+B.br(d).W(0)+"#"+B.dk(d)))
v=new B.x(0,0,0+v.a,0+v.b)}else v=u.bN(w)
return v}v.a=null
v.b=0
x.ej(new A.oES(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.P(B.cA(r+B.br(d).W(0)+"#"+B.dk(d)))
return new B.x(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.eh){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
v3r(d,e,f){var x
switch(d.a){case 0:x=C.q0
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.q0
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.q0
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.q0
break
default:x=null}return x},
bVQ:function bVQ(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
a8O:function a8O(d,e,f){this.dZ$=d
this.ak$=e
this.a=f},
cde:function cde(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.O=d
_.a0=e
_.V=f
_.ai=g
_.az=h
_.aH=i
_.aM=j
_.b6=k
_.cK$=l
_.a6$=m
_.bw$=n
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
oET:function oET(){},
oES:function oES(d){this.a=d},
oEU:function oEU(){},
oEW:function oEW(){},
oEV:function oEV(){},
oEY:function oEY(){},
oEX:function oEX(){},
n3G:function n3G(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
fyN:function fyN(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
drR:function drR(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
hpl:function hpl(){},
hpm:function hpm(){}},D
B=c[0]
C=c[2]
E=c[436]
A=a.updateHolder(c[398],A)
D=c[481]
A.bVQ.prototype={
aF(d){var x=this,w=null,v=B.eg(d),u=new B.as(w,y.F)
u.am(w,y.d)
u=new A.cde(x.e,x.f,x.r,D.A,x.x,x.y,v,C.c,0,w,w,new B.b4(),u)
u.aE()
u.E(0,w)
return u},
aW(d,e){var x,w=this
y.l.a(e)
e.sfT(w.e)
e.sjU(w.f)
e.sqA(w.r)
e.sb5F(D.A)
e.sYl(w.x)
e.sb_U(w.y)
x=B.eg(d)
e.scC(x)
e.sb6v(C.c)}}
A.a8O.prototype={}
A.cde.prototype={
sfT(d){if(this.O===d)return
this.O=d
this.ah()},
sjU(d){if(this.a0===d)return
this.a0=d
this.ah()},
sqA(d){if(this.V===d)return
this.V=d
this.ah()},
sb5F(d){if(this.ai===d)return
this.ai=d
this.ah()},
sYl(d){if(this.az===d)return
this.az=d
this.ah()},
sb_U(d){if(this.aH===d)return
this.aH=d
this.ah()},
scC(d){if(this.aM==d)return
this.aM=d
this.ah()},
sb6v(d){if(this.b6===d)return
this.b6=d
this.ah()},
gaJL(){switch(this.O.a){case 0:var x=this.aM===C.E
break
case 1:x=this.b6===C.kj
break
default:x=null}return x},
gaJK(){switch(this.O.a){case 0:var x=this.b6===C.kj
break
case 1:x=this.aM===C.E
break
default:x=null}return x},
eL(d){if(!(d.b instanceof A.a8O))d.b=new A.a8O(null,null,C.L)},
dgo(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.O.a){case 0:x=new B.bg([o,m,n,l])
break
case 1:x=new B.bg([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.oET()
s=x.$1(p.gaJL()?v:w)
r=x.$1(p.gaJL()?w:v)
q=x.$1(p.gaJK()?t:u)
return new B.bg([s,r,q,x.$1(p.gaJK()?u:t)])},
cG_(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.Hd){w=x.u$
if(w==null)break
v=w.gbU()
u=C.aE.e8(w.dy,e,v)
t=y.b.a(f.bd(0,u))
s=x.a3.a5(x.af).nS(t)
v=s.a
r=s.b
return new B.x(v,r,v+u.a,r+u.b)}if(!(x instanceof B.bR)||x.u$==null)break
v=x.u$
v.toString}return new B.x(0,0,0+f.a,0+f.b)},
bsu(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.O===C.y,i=j?new B.A(0,a2.b,0,1/0):new B.A(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.drR(B.a([],f)),d=k.a6$,a0=B.av(k).n("aF.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.dgo(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb5(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.drR(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb5(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.fyN(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ak$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.D)(g),++p)g[p].dYq(k.aH)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.az-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.n3G(g,o,a2.aL(j?new B.F(n,m):new B.F(m,n)),m)},
bZ(d){return this.bsu(d,this.gcFZ(),new A.oEU()).c},
bb(d){var x
switch(this.O.a){case 0:x=this.bfO(new A.oEW())
break
case 1:x=this.bZ(new B.A(0,1/0,0,d)).a
break
default:x=null}return x},
b4(d){var x
switch(this.O.a){case 0:x=this.bZ(D.cz).a
break
case 1:x=this.bZ(new B.A(0,1/0,0,d)).a
break
default:x=null}return x},
aU(d){var x
switch(this.O.a){case 0:x=this.bZ(new B.A(0,d,0,1/0)).b
break
case 1:x=this.bfO(new A.oEV())
break
default:x=null}return x},
aV(d){var x
switch(this.O.a){case 0:x=this.bZ(new B.A(0,d,0,1/0)).b
break
case 1:x=this.bZ(D.cz).b
break
default:x=null}return x},
bfO(d){var x,w=this.a6$,v=B.av(this).n("aF.1"),u=0
while(w!=null){u=Math.max(u,B.fl(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ak$}return u},
fm(d){return this.vw(d)},
bs(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.bsu(y.a.a(B.U.prototype.ga4.call(a5)),new A.oEX(),new A.oEY())
a5.fy=a6.c
x=a5.O===C.y
w=x?a5.gH().a:a5.gH().b
v=x?a5.gH().b:a5.gH().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.v3r(a5.ai,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.a0
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.v3r(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gaJL()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gaJK()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
ct(d,e){return this.hZ(d,e)},
I(d,e){return this.hF(d,e)}}
A.n3G.prototype={}
A.fyN.prototype={}
A.drR.prototype={
dYq(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.hpl.prototype={
aN(d){var x,w,v
this.dL(d)
x=this.a6$
for(w=y.B;x!=null;){x.aN(d)
v=x.b
v.toString
x=w.a(v).ak$}},
aB(){var x,w,v
this.dJ()
x=this.a6$
for(w=y.B;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ak$}}}
A.hpm.prototype={}
var z=a.updateTypes(["n(n)","x(H,A,F)"])
A.oET.prototype={
$1(d){return Math.max(0,d)},
$S:7}
A.oES.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:38}
A.oEU.prototype={
$2(d,e){return d.a1(C.aE,e,d.gbU())},
$S:45}
A.oEW.prototype={
$1(d){return d.a1(C.aV,1/0,d.gb3())},
$S:28}
A.oEV.prototype={
$1(d){return d.a1(C.bB,1/0,d.gbj())},
$S:28}
A.oEY.prototype={
$2(d,e){d.bn(e,!0)
return d.gH()},
$S:45}
A.oEX.prototype={
$3(d,e,f){return A.w3q(d)},
$S:2061};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.cde.prototype,"gcFZ",0,3,null,["$3"],["cG_"],1,0,0)
w(v,"gb3","bb",0)
w(v,"gaI","b4",0)
w(v,"gbj","aU",0)
w(v,"gb9","aV",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bVQ,B.dG)
v(A.a8O,B.ef)
v(A.hpl,B.H)
v(A.hpm,A.hpl)
v(A.cde,A.hpm)
u(B.dp,[A.oET,A.oES,A.oEW,A.oEV,A.oEX])
u(B.e9,[A.oEU,A.oEY])
u(B.ag,[A.n3G,A.fyN,A.drR])
x(A.hpl,B.aF)
w(A.hpm,B.bu)})()
B.cB(b.typeUniverse,JSON.parse('{"bVQ":{"dG":[],"aU":[],"b":[]},"a8O":{"ef":["H"],"eh":[],"fS":["H"],"fo":[]},"cde":{"bu":["H","a8O"],"H":[],"aF":["H","a8O"],"U":[],"aX":[],"aF.1":"a8O","bu.1":"a8O","bu.0":"H","aF.0":"H"}}'))
var y={a:B.Q("A"),d:B.Q("cv"),v:B.Q("o<fyN>"),o:B.Q("o<drR>"),h:B.Q("o<n>"),F:B.Q("as<cv>"),b:B.Q("q"),B:B.Q("a8O"),l:B.Q("cde")}};
(a=>{a["zVK50gwWIBEzbSmF2BECLZ6leGk="]=a.current})($__dart_deferred_initializers__);