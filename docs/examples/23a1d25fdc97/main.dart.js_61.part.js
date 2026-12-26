((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
ED(d,e,f,g,h,i,j){var x=A.aL(i,j),w=h==null?new B.hFC(j):h
return new B.kZ(d,f,!0,w,x,g,E.es,A.aq(y.o),$.a4(),j.m("kZ<0>"))},
qh7(d,e){return J.VK(d,e)},
cP:function cP(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.$ti=i},
aLZ:function aLZ(d,e){this.a=d
this.b=e},
kZ:function kZ(d,e,f,g,h,i,j,k,l,m){var _=this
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
hFC:function hFC(d){this.a=d},
hFF:function hFF(d,e){this.a=d
this.b=e},
hFD:function hFD(d,e){this.a=d
this.b=e},
hFE:function hFE(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,E
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[383],B)
D=c[529]
E=c[772]
B.cP.prototype={
gdj(){return this.b}}
B.aLZ.prototype={
a9(){return"RawDataTableSelection."+this.b}}
B.kZ.prototype={
sSH(d){var x,w,v,u,t=this,s=A.aL(d,A.ap(t).m("kZ.R"))
t.e=s
x=A.aq(y.o)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,A.A)(s),++u)x.G(0,v.$1(s[u]))
t.z.HA(x.gmN(x),!1)
t.awh(!0)},
sBB(d){if(d===this.w)return
this.w=d
this.a1a()},
ig(d,e){var x=this
if(C.d.jV(x.a,new B.hFF(x,e)).d==null)return
if(x.x!==e){x.x=e
x.y=E.es}else if(x.y===E.es)x.y=E.oC
else{x.x=null
x.y=E.es}x.a1a()},
gyQ(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.as
if(l!=null)return l
x=m.b
w=A.ap(m)
v=A.a([],w.m("o<kZ.R>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,A.A)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.d.jV(m.a,new B.hFD(m,o)).d
u.toString
t=A.au(y.o,y.e)
for(s=m.d,n=0;n<v.length;++n)t.a_(0,s.$1(v[n]),n)
C.d.ig(v,new B.hFE(m,u,m.y===E.es?1:-1,t))}return m.as=A.oY(v,w.m("kZ.R"))},
sbCu(d){var x=this,w=x.r,v=x.f
if(v==null)v=0
x.f=d
x.r=d==null?0:C.p.iu(w*v,d)
x.awh(!0)},
giG(){var x=this.f
if(x==null||this.gyQ().length===0)return 1
return C.p.iu(this.gyQ().length+x-1,x)},
pU(d){var x=this,w=C.p.E(d,0,x.giG()-1)
if(w===x.r)return
x.r=w
x.P()},
gnB(){var x,w=this,v=w.f
if(v==null)return w.gyQ()
x=w.r*v
if(x>=w.gyQ().length)return D.k5
return C.d.jy(w.gyQ(),x,C.p.E(x+v,0,w.gyQ().length))},
RS(d){return this.z.k(0,this.d.$1(d))},
gbHD(){var x,w,v,u,t=this,s=A.ap(t),r=s.m("o<kZ.R>"),q=A.a([],r)
for(x=t.gyQ(),w=x.length,v=0;v<w;++v){u=x[v]
if(t.RS(u))q.push(u)}r=A.a([],r)
for(x=t.e,w=x.length,v=0;v<x.length;x.length===w||(0,A.A)(x),++v){u=x[v]
if(t.RS(u)&&!C.d.k(q,u))r.push(u)}s=A.aL(q,s.m("kZ.R"))
C.d.D(s,r)
return s},
gy0(){return this.z.a},
bEK(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.Q
if(e&&n!=null){x=A.a([],y.h)
for(w=q.gyQ(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.d.dR(x,n)
s=C.d.dR(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.D(0,C.d.jy(x,r,(p?s:t)+1))
q.P()
return}}p=q.z
if(!p.au(0,o))p.G(0,o)
q.Q=o
q.P()},
gqH(){var x=this.gnB(),w=new A.aS(x,this.ga8E(),A.aP(x).m("aS<1>")).gag(0)
if(w===0)return D.QB
return w===x.length?D.na:D.zM},
BF(){var x,w,v,u,t=this,s=A.a([],y.h)
for(x=t.gnB(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,A.A)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gqH()===D.na)x.wX(s)
else x.D(0,s)
t.P()},
awh(d){var x=this
x.as=null
x.r=d?C.p.E(x.r,0,x.giG()-1):0
x.P()},
a1a(){return this.awh(!1)}}
var z=a.updateTypes(["~(y)","x(a8?)","~()"])
B.hFC.prototype={
$1(d){return d},
$S(){return this.a.m("a8(0)")}}
B.hFF.prototype={
$1(d){return d.a===this.b},
$S(){return A.ap(this.a).m("x(cP<kZ.R>)")}}
B.hFD.prototype={
$1(d){return d.a===this.b},
$S(){return A.ap(this.a).m("x(cP<kZ.R>)")}}
B.hFE.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=B.qh7(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.u(0,x.$1(d))
w.toString
x=u.u(0,x.$1(e))
x.toString
x=C.p.eD(w,x)
u=x}return u},
$S(){return A.ap(this.a).m("y(kZ.R,kZ.R)")}};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=B.kZ.prototype,"gt8","pU",0)
x(v,"ga8E","RS",1)
w(v,"gBE","BF",2)})();(function inheritance(){var x=a.inherit,w=a.inheritMany
x(B.cP,A.a8)
x(B.aLZ,A.fU)
x(B.kZ,A.o8)
w(A.d5,[B.hFC,B.hFF,B.hFD])
x(B.hFE,A.dR)})()
A.cv(b.typeUniverse,JSON.parse('{"kZ":{"W":[],"kZ.R":"1"}}'))
var y={h:A.M("o<a8>"),o:A.M("a8"),e:A.M("y")};(function constants(){var x=a.makeConstList
D.k5=x([],A.M("o<0&>"))
D.QB=new B.aLZ(0,"none")
D.zM=new B.aLZ(1,"some")
D.na=new B.aLZ(2,"all")})()};
(a=>{a["gx5PV/P4MgwZfevo+iwMromaNiA="]=a.current})($__dart_deferred_initializers__);