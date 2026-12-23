((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
Ef(d,e,f,g,h,i,j){var x=A.aL(i,j),w=h==null?new B.hyS(j):h
return new B.kW(d,f,!0,w,x,g,E.eo,A.ap(y.o),$.a5(),j.m("kW<0>"))},
q2_(d,e){return J.a80(d,e)},
cN:function cN(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.$ti=i},
aKu:function aKu(d,e){this.a=d
this.b=e},
kW:function kW(d,e,f,g,h,i,j,k,l,m){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=0
_.w=""
_.x=null
_.y=j
_.z=k
_.as=_.Q=null
_.id$=0
_.k1$=l
_.k3$=_.k2$=0
_.$ti=m},
hyS:function hyS(d){this.a=d},
hyV:function hyV(d,e){this.a=d
this.b=e},
hyT:function hyT(d,e){this.a=d
this.b=e},
hyU:function hyU(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,E
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[373],B)
D=c[519]
E=c[762]
B.cN.prototype={
gdi(){return this.b}}
B.aKu.prototype={
a9(){return"RawDataTableSelection."+this.b}}
B.kW.prototype={
sRx(d){var x,w,v,u,t=this,s=A.aL(d,A.as(t).m("kW.R"))
t.e=s
x=A.ap(y.o)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,A.A)(s),++u)x.G(0,v.$1(s[u]))
t.z.GU(x.gmL(x),!1)
t.atD(!0)},
sAW(d){if(d===this.w)return
this.w=d
this.a_A()},
iM(d,e){var x=this
if(C.d.jR(x.a,new B.hyV(x,e)).d==null)return
if(x.x!==e){x.x=e
x.y=E.eo}else if(x.y===E.eo)x.y=E.ou
else{x.x=null
x.y=E.eo}x.a_A()},
gym(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.as
if(l!=null)return l
x=m.b
w=A.as(m)
v=A.a([],w.m("o<kW.R>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,A.A)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.d.jR(m.a,new B.hyT(m,o)).d
u.toString
t=A.av(y.o,y.e)
for(s=m.d,n=0;n<v.length;++n)t.a2(0,s.$1(v[n]),n)
C.d.iM(v,new B.hyU(m,u,m.y===E.eo?1:-1,t))}return m.as=A.oI(v,w.m("kW.R"))},
sbxg(d){var x=this,w=x.r,v=x.f
if(v==null)v=0
x.f=d
x.r=d==null?0:C.p.ix(w*v,d)
x.atD(!0)},
giB(){var x=this.f
if(x==null||this.gym().length===0)return 1
return C.p.ix(this.gym().length+x-1,x)},
pE(d){var x=this,w=C.p.E(d,0,x.giB()-1)
if(w===x.r)return
x.r=w
x.O()},
gno(){var x,w=this,v=w.f
if(v==null)return w.gym()
x=w.r*v
if(x>=w.gym().length)return D.k2
return C.d.ju(w.gym(),x,C.p.E(x+v,0,w.gym().length))},
QK(d){return this.z.k(0,this.d.$1(d))},
gbCr(){var x,w,v,u,t=this,s=A.as(t),r=s.m("o<kW.R>"),q=A.a([],r)
for(x=t.gym(),w=x.length,v=0;v<w;++v){u=x[v]
if(t.QK(u))q.push(u)}r=A.a([],r)
for(x=t.e,w=x.length,v=0;v<x.length;x.length===w||(0,A.A)(x),++v){u=x[v]
if(t.QK(u)&&!C.d.k(q,u))r.push(u)}s=A.aL(q,s.m("kW.R"))
C.d.D(s,r)
return s},
gxy(){return this.z.a},
bzy(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.Q
if(e&&n!=null){x=A.a([],y.h)
for(w=q.gym(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.d.dV(x,n)
s=C.d.dV(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.D(0,C.d.ju(x,r,(p?s:t)+1))
q.O()
return}}p=q.z
if(!p.aw(0,o))p.G(0,o)
q.Q=o
q.O()},
gqq(){var x=this.gno(),w=new A.aT(x,this.ga6U(),A.aO(x).m("aT<1>")).gaf(0)
if(w===0)return D.Q5
return w===x.length?D.n5:D.zg},
B0(){var x,w,v,u,t=this,s=A.a([],y.h)
for(x=t.gno(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,A.A)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gqq()===D.n5)x.wr(s)
else x.D(0,s)
t.O()},
atD(d){var x=this
x.as=null
x.r=d?C.p.E(x.r,0,x.giB()-1):0
x.O()},
a_A(){return this.atD(!1)}}
var z=a.updateTypes(["~(w)","z(a8?)","~()"])
B.hyS.prototype={
$1(d){return d},
$S(){return this.a.m("a8(0)")}}
B.hyV.prototype={
$1(d){return d.a===this.b},
$S(){return A.as(this.a).m("z(cN<kW.R>)")}}
B.hyT.prototype={
$1(d){return d.a===this.b},
$S(){return A.as(this.a).m("z(cN<kW.R>)")}}
B.hyU.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=B.q2_(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.u(0,x.$1(d))
w.toString
x=u.u(0,x.$1(e))
x.toString
x=C.p.eG(w,x)
u=x}return u},
$S(){return A.as(this.a).m("w(kW.R,kW.R)")}};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=B.kW.prototype,"grT","pE",0)
x(v,"ga6U","QK",1)
w(v,"gB_","B0",2)})();(function inheritance(){var x=a.inherit,w=a.inheritMany
x(B.cN,A.a8)
x(B.aKu,A.fZ)
x(B.kW,A.o1)
w(A.d7,[B.hyS,B.hyV,B.hyT])
x(B.hyU,A.dX)})()
A.cw(b.typeUniverse,JSON.parse('{"kW":{"X":[],"kW.R":"1"}}'))
var y={h:A.M("o<a8>"),o:A.M("a8"),e:A.M("w")};(function constants(){var x=a.makeConstList
D.k2=x([],A.M("o<0&>"))
D.Q5=new B.aKu(0,"none")
D.zg=new B.aKu(1,"some")
D.n5=new B.aKu(2,"all")})()};
(a=>{a["mc5h3ObbC2hVNn1hCKbWFOHW0gE="]=a.current})($__dart_deferred_initializers__);