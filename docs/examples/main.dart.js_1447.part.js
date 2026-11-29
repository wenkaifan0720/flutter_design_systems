((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,A={
yR(d,e,f,g,h,i){var x=B.aH(h,i),w=g==null?new A.dRo(i):g
return new A.xd(d,e,w,x,f,C.eF,B.aD(y.K),$.T(),i.k("xd<0>"))},
jzB(d,e){return J.anO(d,e)},
uD(d,e,f,g,h,i,j,k,l){return new A.awZ(e,f,d,i,g,j,h,k,null,l.k("awZ<0>"))},
cU:function cU(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.$ti=h},
aXA:function aXA(d,e){this.a=d
this.b=e},
xd:function xd(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.d=f
_.e=g
_.f=h
_.r=0
_.w=""
_.x=null
_.y=i
_.z=j
_.as=_.Q=null
_.M$=0
_.P$=k
_.ar$=_.au$=0
_.$ti=l},
dRo:function dRo(d){this.a=d},
dRr:function dRr(d,e){this.a=d
this.b=e},
dRp:function dRp(d,e){this.a=d
this.b=e},
dRq:function dRq(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
pO:function pO(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
awZ:function awZ(d,e,f,g,h,i,j,k,l,m){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.a=l
_.$ti=m},
Sy:function Sy(){},
aFo:function aFo(d,e){var _=this
_.d=d
_.e=0
_.c=_.a=null
_.$ti=e},
fLI:function fLI(){},
fLL:function fLL(d,e){this.a=d
this.b=e},
fLM:function fLM(d,e){this.a=d
this.b=e},
fLK:function fLK(d,e){this.a=d
this.b=e},
fLJ:function fLJ(d,e,f){this.a=d
this.b=e
this.c=f},
fLP:function fLP(d,e,f){this.a=d
this.b=e
this.c=f},
fLO:function fLO(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
fLN:function fLN(d,e,f){this.a=d
this.b=e
this.c=f},
fLQ:function fLQ(d,e){this.a=d
this.b=e},
uk(){return b.G.document.createElement("input")}},D,E,I,F,G,K
J=c[1]
B=c[0]
C=c[2]
H=c[381]
A=a.updateHolder(c[172],A)
D=c[346]
E=c[347]
I=c[407]
F=c[278]
G=c[290]
K=c[298]
A.cU.prototype={}
A.aXA.prototype={
a1(){return"RawDataTableSelection."+this.b}}
A.xd.prototype={
sN3(d){var x,w,v,u,t=this,s=B.aH(d,B.a0(t).c)
t.e=s
x=B.aD(y.K)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,B.F)(s),++u)x.H(0,v.$1(s[u]))
t.z.Fl(x.gnw(x),!1)
t.aaJ(!0)},
suM(d){if(d===this.w)return
this.w=d
this.XD()},
ix(d,e){var x=this
if(C.c.nD(x.a,new A.dRr(x,e)).c==null)return
if(x.x!==e){x.x=e
x.y=C.eF}else if(x.y===C.eF)x.y=H.q3
else{x.x=null
x.y=C.eF}x.XD()},
gyz(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.as
if(l!=null)return l
x=m.b
w=B.a0(m)
v=B.a([],w.k("o<1>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,B.F)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.c.nD(m.a,new A.dRp(m,o)).c
u.toString
t=B.aq(y.K,y.S)
for(s=m.d,n=0;n<v.length;++n)t.T(0,s.$1(v[n]),n)
C.c.ix(v,new A.dRq(m,u,m.y===C.eF?1:-1,t))}return m.as=B.oI(v,w.c)},
gl4(){var x=this.f
if(x==null||this.gyz().length===0)return 1
return C.p.jd(this.gyz().length+x-1,x)},
tO(d){var x=this,w=C.p.J(d,0,x.gl4()-1)
if(w===x.r)return
x.r=w
x.W()},
gpB(){var x,w=this,v=w.f
if(v==null)return w.gyz()
x=w.r*v
if(x>=w.gyz().length)return I.j1
return C.c.iQ(w.gyz(),x,C.p.J(x+v,0,w.gyz().length))},
c12(d){return this.z.m(0,this.d.$1(d))},
c7b(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.Q
if(e&&n!=null){x=B.a([],y.f)
for(w=q.gyz(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.c.fG(x,n)
s=C.c.fG(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.D(0,C.c.iQ(x,r,(p?s:t)+1))
q.W()
return}}p=q.z
if(!p.am(0,o))p.H(0,o)
q.Q=o
q.W()},
gqe(){var x=this.gpB(),w=new B.aT(x,this.ga4G(),B.aE(x).k("aT<1>")).gaa(0)
if(w===0)return D.a_m
return w===x.length?D.mN:D.En},
z8(){var x,w,v,u,t=this,s=B.a([],y.f)
for(x=t.gpB(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,B.F)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gqe()===D.mN)x.uN(s)
else x.D(0,s)
t.W()},
aaJ(d){var x=this
x.as=null
x.r=d?C.p.J(x.r,0,x.gl4()-1):0
x.W()},
XD(){return this.aaJ(!1)}}
A.pO.prototype={}
A.awZ.prototype={
p(){return new A.aFo(B.a([],y.J),this.$ti.k("aFo<1>"))}}
A.Sy.prototype={}
A.aFo.prototype={
aq(){this.aC()
this.a.c.af(this.gaaI())},
ai(d){var x,w,v=this
v.ao(d)
x=d.c
if(x!==v.a.c){w=v.gaaI()
x.V(w)
v.a.c.af(w)}},
l(){var x,w,v,u,t,s=this
s.a.c.V(s.gaaI())
for(x=s.d,w=x.length,v=0;v<x.length;x.length===w||(0,B.F)(x),++v){u=x[v]
t=u.ax
if(t!=null)t.an()
u.d0()}s.L()},
XD(){return this.n(new A.fLI())},
bMG(d){var x,w,v,u,t=this
for(x=t.d;w=x.length,w<d;)x.push(B.bG(!0,"RawDataTable row "+w,!0,!0,null,null,!1))
while(x.length>d){w=x.pop()
v=w.ax
if(v!=null)v.an()
w.d0()}if(t.e>=d)t.e=d===0?0:d-1
for(u=0;u<x.length;++u){w=x[u]
v=u!==t.e
if(v!==w.a){w.a=v
v=w.w
if(v!=null){v.wl()
v.d.H(0,w)}}}},
XE(d){var x,w=this.d,v=w.length
if(v===0)return
x=C.p.J(d,0,v-1)
this.n(new A.fLL(this,x))
w[x].bF()},
ayk(d,e,f){var x,w,v
this.n(new A.fLM(this,e))
x=this.a
if(x.w){x=x.c
if(f==null){w=$.eD.fv$
w===$&&B.i()
w=w.a
v=B.a0(w).k("be<2>")
w=new B.be(w,v).m(0,C.kd)||new B.be(w,v).m(0,C.kQ)}else w=f
x.c7b(d,w)}},
ayj(d,e){return this.ayk(d,e,null)},
bhA(d,e){var x,w,v,u,t=this
if(!(e instanceof B.dG)&&!(e instanceof B.h5))return C.ai
x=e.b
w=t.a.c.gpB()
if(x.i(0,C.bs))t.XE(t.e+1)
else if(x.i(0,C.bF))t.XE(t.e-1)
else if(x.i(0,C.cI))t.XE(0)
else if(x.i(0,C.cQ))t.XE(t.d.length-1)
else{if(x.i(0,C.fZ)){v=$.eD.fv$
v===$&&B.i()
v=v.a
u=B.a0(v).k("be<2>")
v=(new B.be(v,u).m(0,C.kd)||new B.be(v,u).m(0,C.kQ))&&t.a.w&&t.e<w.length}else v=!1
if(v){v=t.e
t.ayk(w[v],v,!0)}else return C.ai}return C.aO},
btT(d,e){var x=null,w=this.a,v=w.c,u=e.a===v.x?v.y:x
if(e.c==null)return B.C(x,x,x,w.d.$4(d,e,x,C.z),!0,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.l,x)
if(u==null)w=x
else{w=w.y
if(w==null){w=B.X(d,K.L,y.r)
w=(w==null?C.K:w).gaSK()}w=w.$1(u)}return new B.cD(B.C(x,x,x,F.bT(x,!1,new A.fLJ(this,e,u),!0,x,x,!0,x,!0,x,x,!1,!1,x,!1,!0,C.v,!1,x,x,x,new A.fLK(v,e),x,!1,x,e.b,x,w,x,x,!1,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.l,x),x)},
bHF(d,e,f){var x,w=this,v=null,u=w.a.c,t=u.z.m(0,u.d.$1(e)),s=w.a,r=w.d[f]
s=s.w
x=s?t:v
s=s?t:v
return F.bT(v,!1,new A.fLO(w,e,f,t,u),!1,s,v,!0,v,!1,v,r,!1,!1,new B.au(e,y.x),!1,!0,C.v,!1,v,v,v,new A.fLP(w,e,f),v,t,v,v,x,v,v,v,!1,v)},
h(d){var x,w,v,u,t,s,r=this,q=null,p=r.a.c,o=p.gpB()
r.bMG(o.length)
x=y.p
w=B.a([],x)
for(v=p.a,u=v.length,t=0;t<v.length;v.length===u||(0,B.F)(v),++t)w.push(r.btT(d,v[t]))
v=r.a.r.$2(d,w)
if(v==null){v=B.a([],x)
for(u=w.length,t=0;t<w.length;w.length===u||(0,B.F)(w),++t)v.push(new G.bq(1,C.ac,w[t],q))
w=G.z(v,C.h,q,C.b,C.j,0,q,q)}else w=v
v=B.bF([D.dJH,new B.dm(new A.fLQ(r,p),new B.cu(B.a([],y.k),y.j),y.u)],y.n,y.V)
u=B.a([],x)
for(s=0;s<o.length;++s)u.push(r.bHF(d,o[s],s))
return B.j(B.a([w,B.nW(B.mA(v,B.dj(!1,!1,B.jt(B.j(u,C.n,q,C.b,C.f,0,C.e),q,q),q,q,q,q,!1,q,q,q,r.gbhz(),q,!0)),q,!1,D.cY8)],x),C.n,q,C.b,C.f,0,C.e)}}
var z=a.updateTypes(["~()","~(v)","x(a_?)","ec(bI,dx)","~(Sy)"])
A.dRo.prototype={
$1(d){return d},
$S(){return this.a.k("a_(0)")}}
A.dRr.prototype={
$1(d){return d.a===this.b},
$S(){return B.a0(this.a).k("x(cU<1>)")}}
A.dRp.prototype={
$1(d){return d.a===this.b},
$S(){return B.a0(this.a).k("x(cU<1>)")}}
A.dRq.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=A.jzB(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.q(0,x.$1(d))
w.toString
x=u.q(0,x.$1(e))
x.toString
x=C.p.ep(w,x)
u=x}return u},
$S(){return B.a0(this.a).k("v(1,1)")}}
A.fLI.prototype={
$0(){},
$S:0}
A.fLL.prototype={
$0(){return this.a.e=this.b},
$S:0}
A.fLM.prototype={
$0(){return this.a.e=this.b},
$S:0}
A.fLK.prototype={
$0(){return this.a.ix(0,this.b.a)},
$S:0}
A.fLJ.prototype={
$3(d,e,f){return this.a.a.d.$4(d,this.b,this.c,e)},
$S:29}
A.fLP.prototype={
$0(){return this.a.ayj(this.b,this.c)},
$S:0}
A.fLO.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=this,p=q.a,o=p.a
o.toString
x=q.b
w=q.c
v=B.a([],y.p)
for(u=q.e.a,t=u.length,s=0;s<u.length;u.length===t||(0,B.F)(u),++s){r=u[s]
v.push(p.a.e.$3(d,x,r))}return o.f.$3(d,new A.pO(x,w,q.d,e,new A.fLN(p,x,w)),v)},
$S:29}
A.fLN.prototype={
$0(){return this.a.ayj(this.b,this.c)},
$S:0}
A.fLQ.prototype={
$1(d){return this.a.a.w?this.b.z8():null},
$S:z+4};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u,v=a._instance_2u
var u
x(u=A.xd.prototype,"gIC","tO",1)
x(u,"ga4G","c12",2)
w(u,"gIl","z8",0)
w(u=A.aFo.prototype,"gaaI","XD",0)
v(u,"gbhz","bhA",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a_,[A.cU,A.pO])
w(A.aXA,B.er)
w(A.xd,B.jZ)
x(B.cj,[A.dRo,A.dRr,A.dRp,A.fLJ,A.fLO,A.fLQ])
w(A.dRq,B.d9)
w(A.awZ,B.l)
w(A.Sy,B.bE)
w(A.aFo,B.m)
x(B.da,[A.fLI,A.fLL,A.fLM,A.fLK,A.fLP,A.fLN])})()
B.bO(b.typeUniverse,JSON.parse('{"awZ":{"l":[],"b":[]},"Sy":{"bE":[]},"xd":{"a4":[]},"aFo":{"m":["awZ<1>"]}}'))
B.jp(b.typeUniverse,JSON.parse('{"pO":1}'))
var y=(function rtii(){var x=B.G
return{V:x("ct<bE>"),u:x("dm<Sy>"),J:x("o<bI>"),f:x("o<a_>"),p:x("o<b>"),k:x("o<~(ct<bE>)>"),K:x("a_"),j:x("cu<~(ct<bE>)>"),r:x("dK"),n:x("jo"),x:x("au<a_?>"),S:x("v")}})();(function constants(){var x=a.makeConstList
D.kb=x(["Field notes","Reading list","Trip plan"],B.G("o<n>"))
D.kc=x([E.aBJ,E.P8,E.aBM],B.G("o<+(n,v)>"))
D.a3C=new A.Sy()
D.cY8=new B.cC([C.PJ,D.a3C,C.a0q,D.a3C],B.G("cC<f1,bE>"))
D.a_m=new A.aXA(0,"none")
D.En=new A.aXA(1,"some")
D.mN=new A.aXA(2,"all")
D.kh=new B.aj("A Field Guide",null,null,null,null,null,null,null,null,null,null,null,null,null,null)
D.kj=new B.aj("Drafts folder",null,null,null,null,null,null,null,null,null,null,null,null,null,null)
D.kk=new B.aj("Borrow a book for up to three weeks.",null,null,null,C.a6,null,null,null,null,null,null,null,null,null,null)
D.ek=new B.aj("Planning notes",null,null,null,null,null,null,null,null,null,null,null,null,null,null)
D.dJH=B.cT("Sy")})()};
(a=>{a["b6UnTFmAieJY3Ow9U/7SSEQXm7U="]=a.current})($__dart_deferred_initializers__);