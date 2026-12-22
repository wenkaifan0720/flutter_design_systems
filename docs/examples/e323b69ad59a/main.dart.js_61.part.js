((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
E3(d,e,f,g,h,i,j){var x=A.aL(i,j),w=h==null?new B.hw7(j):h
return new B.kS(d,f,!0,w,x,g,E.ey,A.am(y.o),$.a4(),j.m("kS<0>"))},
pTA(d,e){return J.a7k(d,e)},
cN:function cN(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.$ti=i},
aJq:function aJq(d,e){this.a=d
this.b=e},
kS:function kS(d,e,f,g,h,i,j,k,l,m){var _=this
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
hw7:function hw7(d){this.a=d},
hwa:function hwa(d,e){this.a=d
this.b=e},
hw8:function hw8(d,e){this.a=d
this.b=e},
hw9:function hw9(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,E
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[368],B)
D=c[514]
E=c[757]
B.cN.prototype={
gde(){return this.b}}
B.aJq.prototype={
a9(){return"RawDataTableSelection."+this.b}}
B.kS.prototype={
sRi(d){var x,w,v,u,t=this,s=A.aL(d,A.as(t).m("kS.R"))
t.e=s
x=A.am(y.o)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,A.A)(s),++u)x.G(0,v.$1(s[u]))
t.z.GK(x.gmT(x),!1)
t.at0(!0)},
sAI(d){if(d===this.w)return
this.w=d
this.aaZ()},
iQ(d,e){var x=this
if(C.d.jO(x.a,new B.hwa(x,e)).d==null)return
if(x.x!==e){x.x=e
x.y=E.ey}else if(x.y===E.ey)x.y=E.py
else{x.x=null
x.y=E.ey}x.aaZ()},
gyc(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.as
if(l!=null)return l
x=m.b
w=A.as(m)
v=A.a([],w.m("o<kS.R>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,A.A)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.d.jO(m.a,new B.hw8(m,o)).d
u.toString
t=A.av(y.o,y.e)
for(s=m.d,n=0;n<v.length;++n)t.a3(0,s.$1(v[n]),n)
C.d.iQ(v,new B.hw9(m,u,m.y===E.ey?1:-1,t))}return m.as=A.p0(v,w.m("kS.R"))},
sbvX(d){var x=this,w=x.r,v=x.f
if(v==null)v=0
x.f=d
x.r=d==null?0:C.p.iI(w*v,d)
x.at0(!0)},
giF(){var x=this.f
if(x==null||this.gyc().length===0)return 1
return C.p.iI(this.gyc().length+x-1,x)},
pe(d){var x=this,w=C.p.E(d,0,x.giF()-1)
if(w===x.r)return
x.r=w
x.O()},
gnM(){var x,w=this,v=w.f
if(v==null)return w.gyc()
x=w.r*v
if(x>=w.gyc().length)return D.jZ
return C.d.jr(w.gyc(),x,C.p.E(x+v,0,w.gyc().length))},
Qt(d){return this.z.k(0,this.d.$1(d))},
gbBa(){var x,w,v,u,t=this,s=A.as(t),r=s.m("o<kS.R>"),q=A.a([],r)
for(x=t.gyc(),w=x.length,v=0;v<w;++v){u=x[v]
if(t.Qt(u))q.push(u)}r=A.a([],r)
for(x=t.e,w=x.length,v=0;v<x.length;x.length===w||(0,A.A)(x),++v){u=x[v]
if(t.Qt(u)&&!C.d.k(q,u))r.push(u)}s=A.aL(q,s.m("kS.R"))
C.d.D(s,r)
return s},
gxl(){return this.z.a},
bye(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.Q
if(e&&n!=null){x=A.a([],y.h)
for(w=q.gyc(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.d.dW(x,n)
s=C.d.dW(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.D(0,C.d.jr(x,r,(p?s:t)+1))
q.O()
return}}p=q.z
if(!p.aw(0,o))p.G(0,o)
q.Q=o
q.O()},
gqi(){var x=this.gnM(),w=new A.aT(x,this.ga6t(),A.aP(x).m("aT<1>")).gah(0)
if(w===0)return D.PE
return w===x.length?D.mZ:D.z0},
AM(){var x,w,v,u,t=this,s=A.a([],y.h)
for(x=t.gnM(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,A.A)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gqi()===D.mZ)x.we(s)
else x.D(0,s)
t.O()},
at0(d){var x=this
x.as=null
x.r=d?C.p.E(x.r,0,x.giF()-1):0
x.O()},
aaZ(){return this.at0(!1)}}
var z=a.updateTypes(["~(w)","z(a8?)","~()"])
B.hw7.prototype={
$1(d){return d},
$S(){return this.a.m("a8(0)")}}
B.hwa.prototype={
$1(d){return d.a===this.b},
$S(){return A.as(this.a).m("z(cN<kS.R>)")}}
B.hw8.prototype={
$1(d){return d.a===this.b},
$S(){return A.as(this.a).m("z(cN<kS.R>)")}}
B.hw9.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=B.pTA(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.u(0,x.$1(d))
w.toString
x=u.u(0,x.$1(e))
x.toString
x=C.p.eF(w,x)
u=x}return u},
$S(){return A.as(this.a).m("w(kS.R,kS.R)")}};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=B.kS.prototype,"gti","pe",0)
x(v,"ga6t","Qt",1)
w(v,"gAL","AM",2)})();(function inheritance(){var x=a.inherit,w=a.inheritMany
x(B.cN,A.a8)
x(B.aJq,A.h1)
x(B.kS,A.nX)
w(A.d6,[B.hw7,B.hwa,B.hw8])
x(B.hw9,A.dY)})()
A.cA(b.typeUniverse,JSON.parse('{"kS":{"X":[],"kS.R":"1"}}'))
var y={h:A.M("o<a8>"),o:A.M("a8"),e:A.M("w")};(function constants(){var x=a.makeConstList
D.jZ=x([],A.M("o<0&>"))
D.PE=new B.aJq(0,"none")
D.z0=new B.aJq(1,"some")
D.mZ=new B.aJq(2,"all")})()};
(a=>{a["XJnRcAvO5FOYzPcmunhpeBo3LPE="]=a.current})($__dart_deferred_initializers__);