((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
Ef(d,e,f,g,h,i,j){var x=A.aL(i,j),w=h==null?new B.hyh(j):h
return new B.kV(d,f,!0,w,x,g,E.et,A.an(y.o),$.a5(),j.m("kV<0>"))},
q0_(d,e){return J.a7U(d,e)},
cN:function cN(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.$ti=i},
aKo:function aKo(d,e){this.a=d
this.b=e},
kV:function kV(d,e,f,g,h,i,j,k,l,m){var _=this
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
hyh:function hyh(d){this.a=d},
hyk:function hyk(d,e){this.a=d
this.b=e},
hyi:function hyi(d,e){this.a=d
this.b=e},
hyj:function hyj(d,e,f,g){var _=this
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
B.aKo.prototype={
a9(){return"RawDataTableSelection."+this.b}}
B.kV.prototype={
sRq(d){var x,w,v,u,t=this,s=A.aL(d,A.as(t).m("kV.R"))
t.e=s
x=A.an(y.o)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,A.B)(s),++u)x.G(0,v.$1(s[u]))
t.z.GO(x.gmK(x),!1)
t.atk(!0)},
sAO(d){if(d===this.w)return
this.w=d
this.abc()},
iF(d,e){var x=this
if(C.d.jR(x.a,new B.hyk(x,e)).d==null)return
if(x.x!==e){x.x=e
x.y=E.et}else if(x.y===E.et)x.y=E.pG
else{x.x=null
x.y=E.et}x.abc()},
gyg(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.as
if(l!=null)return l
x=m.b
w=A.as(m)
v=A.a([],w.m("o<kV.R>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,A.B)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.d.jR(m.a,new B.hyi(m,o)).d
u.toString
t=A.av(y.o,y.e)
for(s=m.d,n=0;n<v.length;++n)t.a2(0,s.$1(v[n]),n)
C.d.iF(v,new B.hyj(m,u,m.y===E.et?1:-1,t))}return m.as=A.oI(v,w.m("kV.R"))},
sbwI(d){var x=this,w=x.r,v=x.f
if(v==null)v=0
x.f=d
x.r=d==null?0:C.q.iG(w*v,d)
x.atk(!0)},
giz(){var x=this.f
if(x==null||this.gyg().length===0)return 1
return C.q.iG(this.gyg().length+x-1,x)},
pB(d){var x=this,w=C.q.E(d,0,x.giz()-1)
if(w===x.r)return
x.r=w
x.O()},
gnm(){var x,w=this,v=w.f
if(v==null)return w.gyg()
x=w.r*v
if(x>=w.gyg().length)return D.k2
return C.d.ju(w.gyg(),x,C.q.E(x+v,0,w.gyg().length))},
QD(d){return this.z.k(0,this.d.$1(d))},
gbBV(){var x,w,v,u,t=this,s=A.as(t),r=s.m("o<kV.R>"),q=A.a([],r)
for(x=t.gyg(),w=x.length,v=0;v<w;++v){u=x[v]
if(t.QD(u))q.push(u)}r=A.a([],r)
for(x=t.e,w=x.length,v=0;v<x.length;x.length===w||(0,A.B)(x),++v){u=x[v]
if(t.QD(u)&&!C.d.k(q,u))r.push(u)}s=A.aL(q,s.m("kV.R"))
C.d.D(s,r)
return s},
gxt(){return this.z.a},
bz0(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.Q
if(e&&n!=null){x=A.a([],y.h)
for(w=q.gyg(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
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
gqn(){var x=this.gnm(),w=new A.aT(x,this.ga6z(),A.aO(x).m("aT<1>")).gaf(0)
if(w===0)return D.PW
return w===x.length?D.n5:D.zb},
AT(){var x,w,v,u,t=this,s=A.a([],y.h)
for(x=t.gnm(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,A.B)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gqn()===D.n5)x.wq(s)
else x.D(0,s)
t.O()},
atk(d){var x=this
x.as=null
x.r=d?C.q.E(x.r,0,x.giz()-1):0
x.O()},
abc(){return this.atk(!1)}}
var z=a.updateTypes(["~(w)","z(a8?)","~()"])
B.hyh.prototype={
$1(d){return d},
$S(){return this.a.m("a8(0)")}}
B.hyk.prototype={
$1(d){return d.a===this.b},
$S(){return A.as(this.a).m("z(cN<kV.R>)")}}
B.hyi.prototype={
$1(d){return d.a===this.b},
$S(){return A.as(this.a).m("z(cN<kV.R>)")}}
B.hyj.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=B.q0_(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.u(0,x.$1(d))
w.toString
x=u.u(0,x.$1(e))
x.toString
x=C.q.eG(w,x)
u=x}return u},
$S(){return A.as(this.a).m("w(kV.R,kV.R)")}};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=B.kV.prototype,"grS","pB",0)
x(v,"ga6z","QD",1)
w(v,"gAS","AT",2)})();(function inheritance(){var x=a.inherit,w=a.inheritMany
x(B.cN,A.a8)
x(B.aKo,A.fY)
x(B.kV,A.o1)
w(A.d7,[B.hyh,B.hyk,B.hyi])
x(B.hyj,A.dX)})()
A.cw(b.typeUniverse,JSON.parse('{"kV":{"X":[],"kV.R":"1"}}'))
var y={h:A.M("o<a8>"),o:A.M("a8"),e:A.M("w")};(function constants(){var x=a.makeConstList
D.k2=x([],A.M("o<0&>"))
D.PW=new B.aKo(0,"none")
D.zb=new B.aKo(1,"some")
D.n5=new B.aKo(2,"all")})()};
(a=>{a["pA/Wh/T9yHesNaWOSlqRSrXIWyA="]=a.current})($__dart_deferred_initializers__);