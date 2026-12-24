((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
Ee(d,e,f,g,h,i,j){var x=A.aL(i,j),w=h==null?new B.hzi(j):h
return new B.kV(d,f,!0,w,x,g,E.eo,A.ap(y.o),$.a4(),j.m("kV<0>"))},
q2P(d,e){return J.a8a(d,e)},
cN:function cN(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.$ti=i},
aKK:function aKK(d,e){this.a=d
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
hzi:function hzi(d){this.a=d},
hzl:function hzl(d,e){this.a=d
this.b=e},
hzj:function hzj(d,e){this.a=d
this.b=e},
hzk:function hzk(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,E
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[375],B)
D=c[521]
E=c[764]
B.cN.prototype={
gdi(){return this.b}}
B.aKK.prototype={
a9(){return"RawDataTableSelection."+this.b}}
B.kV.prototype={
sRz(d){var x,w,v,u,t=this,s=A.aL(d,A.as(t).m("kV.R"))
t.e=s
x=A.ap(y.o)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,A.A)(s),++u)x.G(0,v.$1(s[u]))
t.z.GV(x.gmL(x),!1)
t.atJ(!0)},
sAX(d){if(d===this.w)return
this.w=d
this.a_C()},
iM(d,e){var x=this
if(C.d.jR(x.a,new B.hzl(x,e)).d==null)return
if(x.x!==e){x.x=e
x.y=E.eo}else if(x.y===E.eo)x.y=E.ov
else{x.x=null
x.y=E.eo}x.a_C()},
gyn(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.as
if(l!=null)return l
x=m.b
w=A.as(m)
v=A.a([],w.m("o<kV.R>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,A.A)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.d.jR(m.a,new B.hzj(m,o)).d
u.toString
t=A.av(y.o,y.e)
for(s=m.d,n=0;n<v.length;++n)t.a2(0,s.$1(v[n]),n)
C.d.iM(v,new B.hzk(m,u,m.y===E.eo?1:-1,t))}return m.as=A.oK(v,w.m("kV.R"))},
sbxs(d){var x=this,w=x.r,v=x.f
if(v==null)v=0
x.f=d
x.r=d==null?0:C.p.ix(w*v,d)
x.atJ(!0)},
giB(){var x=this.f
if(x==null||this.gyn().length===0)return 1
return C.p.ix(this.gyn().length+x-1,x)},
pE(d){var x=this,w=C.p.E(d,0,x.giB()-1)
if(w===x.r)return
x.r=w
x.O()},
gno(){var x,w=this,v=w.f
if(v==null)return w.gyn()
x=w.r*v
if(x>=w.gyn().length)return D.k2
return C.d.ju(w.gyn(),x,C.p.E(x+v,0,w.gyn().length))},
QM(d){return this.z.k(0,this.d.$1(d))},
gbCE(){var x,w,v,u,t=this,s=A.as(t),r=s.m("o<kV.R>"),q=A.a([],r)
for(x=t.gyn(),w=x.length,v=0;v<w;++v){u=x[v]
if(t.QM(u))q.push(u)}r=A.a([],r)
for(x=t.e,w=x.length,v=0;v<x.length;x.length===w||(0,A.A)(x),++v){u=x[v]
if(t.QM(u)&&!C.d.k(q,u))r.push(u)}s=A.aL(q,s.m("kV.R"))
C.d.D(s,r)
return s},
gxz(){return this.z.a},
bzL(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.Q
if(e&&n!=null){x=A.a([],y.h)
for(w=q.gyn(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.d.dW(x,n)
s=C.d.dW(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.D(0,C.d.ju(x,r,(p?s:t)+1))
q.O()
return}}p=q.z
if(!p.aw(0,o))p.G(0,o)
q.Q=o
q.O()},
gqs(){var x=this.gno(),w=new A.aT(x,this.ga6W(),A.aO(x).m("aT<1>")).gaf(0)
if(w===0)return D.Q7
return w===x.length?D.n5:D.zj},
B1(){var x,w,v,u,t=this,s=A.a([],y.h)
for(x=t.gno(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,A.A)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gqs()===D.n5)x.ws(s)
else x.D(0,s)
t.O()},
atJ(d){var x=this
x.as=null
x.r=d?C.p.E(x.r,0,x.giB()-1):0
x.O()},
a_C(){return this.atJ(!1)}}
var z=a.updateTypes(["~(w)","z(a8?)","~()"])
B.hzi.prototype={
$1(d){return d},
$S(){return this.a.m("a8(0)")}}
B.hzl.prototype={
$1(d){return d.a===this.b},
$S(){return A.as(this.a).m("z(cN<kV.R>)")}}
B.hzj.prototype={
$1(d){return d.a===this.b},
$S(){return A.as(this.a).m("z(cN<kV.R>)")}}
B.hzk.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=B.q2P(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.u(0,x.$1(d))
w.toString
x=u.u(0,x.$1(e))
x.toString
x=C.p.eF(w,x)
u=x}return u},
$S(){return A.as(this.a).m("w(kV.R,kV.R)")}};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=B.kV.prototype,"grS","pE",0)
x(v,"ga6W","QM",1)
w(v,"gB0","B1",2)})();(function inheritance(){var x=a.inherit,w=a.inheritMany
x(B.cN,A.a8)
x(B.aKK,A.fW)
x(B.kV,A.o3)
w(A.d6,[B.hzi,B.hzl,B.hzj])
x(B.hzk,A.dU)})()
A.cv(b.typeUniverse,JSON.parse('{"kV":{"X":[],"kV.R":"1"}}'))
var y={h:A.M("o<a8>"),o:A.M("a8"),e:A.M("w")};(function constants(){var x=a.makeConstList
D.k2=x([],A.M("o<0&>"))
D.Q7=new B.aKK(0,"none")
D.zj=new B.aKK(1,"some")
D.n5=new B.aKK(2,"all")})()};
(a=>{a["Zuaa37XgpgJ1GM5816jnc5z8sZ0="]=a.current})($__dart_deferred_initializers__);