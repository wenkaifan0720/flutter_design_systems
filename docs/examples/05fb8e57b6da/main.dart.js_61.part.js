((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
Ex(d,e,f,g,h,i,j){var x=A.aL(i,j),w=h==null?new B.hEn(j):h
return new B.kZ(d,f,!0,w,x,g,E.er,A.aq(y.o),$.a4(),j.m("kZ<0>"))},
qed(d,e){return J.VA(d,e)},
cO:function cO(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.$ti=i},
aLB:function aLB(d,e){this.a=d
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
hEn:function hEn(d){this.a=d},
hEq:function hEq(d,e){this.a=d
this.b=e},
hEo:function hEo(d,e){this.a=d
this.b=e},
hEp:function hEp(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,E
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[380],B)
D=c[526]
E=c[769]
B.cO.prototype={
gdj(){return this.b}}
B.aLB.prototype={
a9(){return"RawDataTableSelection."+this.b}}
B.kZ.prototype={
sSB(d){var x,w,v,u,t=this,s=A.aL(d,A.ap(t).m("kZ.R"))
t.e=s
x=A.aq(y.o)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,A.A)(s),++u)x.G(0,v.$1(s[u]))
t.z.Hv(x.gmK(x),!1)
t.aw2(!0)},
sBt(d){if(d===this.w)return
this.w=d
this.a15()},
ic(d,e){var x=this
if(C.d.jT(x.a,new B.hEq(x,e)).d==null)return
if(x.x!==e){x.x=e
x.y=E.er}else if(x.y===E.er)x.y=E.oB
else{x.x=null
x.y=E.er}x.a15()},
gyL(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.as
if(l!=null)return l
x=m.b
w=A.ap(m)
v=A.a([],w.m("o<kZ.R>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,A.A)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.d.jT(m.a,new B.hEo(m,o)).d
u.toString
t=A.at(y.o,y.e)
for(s=m.d,n=0;n<v.length;++n)t.a_(0,s.$1(v[n]),n)
C.d.ic(v,new B.hEp(m,u,m.y===E.er?1:-1,t))}return m.as=A.oY(v,w.m("kZ.R"))},
sbC4(d){var x=this,w=x.r,v=x.f
if(v==null)v=0
x.f=d
x.r=d==null?0:C.p.it(w*v,d)
x.aw2(!0)},
giF(){var x=this.f
if(x==null||this.gyL().length===0)return 1
return C.p.it(this.gyL().length+x-1,x)},
pS(d){var x=this,w=C.p.E(d,0,x.giF()-1)
if(w===x.r)return
x.r=w
x.P()},
gnA(){var x,w=this,v=w.f
if(v==null)return w.gyL()
x=w.r*v
if(x>=w.gyL().length)return D.k4
return C.d.jx(w.gyL(),x,C.p.E(x+v,0,w.gyL().length))},
RN(d){return this.z.k(0,this.d.$1(d))},
gbHb(){var x,w,v,u,t=this,s=A.ap(t),r=s.m("o<kZ.R>"),q=A.a([],r)
for(x=t.gyL(),w=x.length,v=0;v<w;++v){u=x[v]
if(t.RN(u))q.push(u)}r=A.a([],r)
for(x=t.e,w=x.length,v=0;v<x.length;x.length===w||(0,A.A)(x),++v){u=x[v]
if(t.RN(u)&&!C.d.k(q,u))r.push(u)}s=A.aL(q,s.m("kZ.R"))
C.d.D(s,r)
return s},
gxX(){return this.z.a},
bEj(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.Q
if(e&&n!=null){x=A.a([],y.h)
for(w=q.gyL(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.d.dR(x,n)
s=C.d.dR(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.D(0,C.d.jx(x,r,(p?s:t)+1))
q.P()
return}}p=q.z
if(!p.av(0,o))p.G(0,o)
q.Q=o
q.P()},
gqH(){var x=this.gnA(),w=new A.aS(x,this.ga8y(),A.aP(x).m("aS<1>")).gaf(0)
if(w===0)return D.Qx
return w===x.length?D.n9:D.zI},
Bx(){var x,w,v,u,t=this,s=A.a([],y.h)
for(x=t.gnA(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,A.A)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gqH()===D.n9)x.wU(s)
else x.D(0,s)
t.P()},
aw2(d){var x=this
x.as=null
x.r=d?C.p.E(x.r,0,x.giF()-1):0
x.P()},
a15(){return this.aw2(!1)}}
var z=a.updateTypes(["~(x)","y(a8?)","~()"])
B.hEn.prototype={
$1(d){return d},
$S(){return this.a.m("a8(0)")}}
B.hEq.prototype={
$1(d){return d.a===this.b},
$S(){return A.ap(this.a).m("y(cO<kZ.R>)")}}
B.hEo.prototype={
$1(d){return d.a===this.b},
$S(){return A.ap(this.a).m("y(cO<kZ.R>)")}}
B.hEp.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=B.qed(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.u(0,x.$1(d))
w.toString
x=u.u(0,x.$1(e))
x.toString
x=C.p.eA(w,x)
u=x}return u},
$S(){return A.ap(this.a).m("x(kZ.R,kZ.R)")}};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=B.kZ.prototype,"gt5","pS",0)
x(v,"ga8y","RN",1)
w(v,"gBw","Bx",2)})();(function inheritance(){var x=a.inherit,w=a.inheritMany
x(B.cO,A.a8)
x(B.aLB,A.fY)
x(B.kZ,A.oa)
w(A.d7,[B.hEn,B.hEq,B.hEo])
x(B.hEp,A.dR)})()
A.cv(b.typeUniverse,JSON.parse('{"kZ":{"W":[],"kZ.R":"1"}}'))
var y={h:A.M("o<a8>"),o:A.M("a8"),e:A.M("x")};(function constants(){var x=a.makeConstList
D.k4=x([],A.M("o<0&>"))
D.Qx=new B.aLB(0,"none")
D.zI=new B.aLB(1,"some")
D.n9=new B.aLB(2,"all")})()};
(a=>{a["y6hvPAwF5AvfDAWx+6NIZFamiH4="]=a.current})($__dart_deferred_initializers__);