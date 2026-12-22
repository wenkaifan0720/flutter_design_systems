((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,E,A={
pfH(d,e){var x,w,v,u
if(d===e)return!0
if(d.Q!=null)x=!(d.b&&C.d.cL(d.geu(),B.hG()))||d.gm8()
else x=!0
if(x)return!1
for(x=d.geu(),w=x.length,v=0;v<x.length;x.length===w||(0,B.A)(x),++v){u=x[v]
if(u instanceof B.qR&&u.gm8()&&u!==e&&!C.d.k(e.geu(),u))return!1}return!0},
pXf(d){var x=d.e
if(x==null)x=null
else{x=x.cR(y.o)
x=x==null?null:x.w}return x===C.C},
iS:function iS(d,e,f){this.c=d
this.a=e
this.$ti=f},
coj:function coj(d){var _=this
_.d=null
_.e=$
_.c=_.a=null
_.$ti=d},
kSf:function kSf(d,e,f){this.a=d
this.b=e
this.c=f},
kSg:function kSg(d){this.a=d},
kSh:function kSh(d){this.a=d},
eBD:function eBD(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.mV$=f
_.a=g
_.$ti=h},
lXV:function lXV(d,e,f){this.a=d
this.b=e
this.c=f},
lXX:function lXX(d,e,f){this.a=d
this.b=e
this.c=f},
lXY:function lXY(d){this.a=d},
lXW:function lXW(d){this.a=d},
bqw:function bqw(d,e,f,g){var _=this
_.y=d
_.b=e
_.c=null
_.id$=0
_.k1$=f
_.k3$=_.k2$=0
_.$ti=g},
ifv:function ifv(d){this.a=d},
ifu:function ifu(d,e){this.a=d
this.b=e}}
J=c[1]
B=c[0]
C=c[2]
D=c[355]
E=c[369]
A=a.updateHolder(c[333],A)
A.iS.prototype={
p(){return new A.coj(this.$ti.m("coj<1>"))}}
A.coj.prototype={
gaTX(){var x,w=this,v=w.e
if(v===$){x=new A.bqw(w,C.Js,$.a4(),w.$ti.m("bqw<1>"))
x.sGg(B.bO([C.l_,new D.FX(x.gcyE()),C.l0,new D.FX(x.gcyM()),C.il,new D.FX(x.gctK()),C.iQ,new D.FX(x.gctM())],y.x,y.v))
w.e!==$&&B.aG()
w.e=x
v=x}return v},
l(){var x=this.gaTX()
x.k1$=$.a4()
x.id$=0
this.P()},
gaA7(){var x=this,w=x.d,v=B.am(x.$ti.m("uP<1>"))
if(w==null||x.c==null)return v
x.c.ef(new A.kSf(x,w,v))
return v},
h(d){var x,w=this,v=w.$ti
w.d=E.oF(d,v.c)
x=w.gaTX()
return B.oxH(B.fE(w.a.c,null,null,new A.eBD(new A.kSg(w),new A.kSh(w),B.av(y.y,y.g),B.b5L(),v.m("eBD<1>"))),null,x)}}
A.eBD.prototype={
Ch(d,e){var x,w,v,u,t=this,s={},r=t.MZ(d,e),q=t.d.$0(),p=t.e.$0()
s.a=null
for(x=q.gaR(q);x.B();){w=x.gF()
if(J.H(w.gMb(),p)){s.a=w
break}}x=s.a
if(x!=null&&!A.pfH(x.geh(),e))if(!q.c4(0,new A.lXV(t,B.tW(d,B.aO(d).c),e)))s.a=null
if(s.a==null){v=B.av(y.c,t.$ti.m("uP<1>"))
for(x=q.gaR(q);x.B();){w=x.gF()
v.a3(0,w.geh(),w)}for(x=J.S(r);x.B();){u=v.u(0,x.gF())
s.a=u
if(u!=null)break}}if(s.a==null)return r
return t.MZ(new B.aT(d,new A.lXW(q.qq(0,new A.lXX(s,t,e)).rD(0,new A.lXY(t),y.c).pU(0)),B.aO(d).m("aT<1>")),e)}}
A.bqw.prototype={
akP(d,e){if(!this.y.gaA7().c4(0,new A.ifv(this)))return C.aB
return this.aSz(d,e)},
ctL(){return this.bc2(!0)},
ctN(){return this.bc2(!1)},
cyF(){return this.aA6(!1,!0)},
cyN(){return this.aA6(!0,!0)},
aA6(d,e){var x,w,v,u,t,s,r,q,p,o={},n=this.y,m=n.gaA7(),l=n.d
if(m.a<2||l==null)return
n=B.as(m).c
w=B.fQ(m,m.r,n)
v=w.$ti.c
for(;;){if(!w.B()){x=null
break}u=w.d
x=u==null?v.a(u):u
if(x.geh().gbD())break}if(x==null)return
t=x.geh()
w=B.a([],y.k)
for(n=B.fQ(m,m.r,n),v=n.$ti.c;n.B();){u=n.d
if(u==null)u=v.a(u)
if(u.gjM())w.push(u.geh())}if(w.length===0)return
s=e&&C.d.cL(w,A.qAG())
if(s&&!x.gjM())w.push(t)
r=J.Gf(B.bmm(w))
q=(s?!d:d)?r:new B.dy(r,B.aO(r).m("dy<1>"))
n=J.iQ(q)
p=n.gaR(q)
o.a=null
while(p.B())if(p.gF()===t){if(p.B())o.a=p.gF()
break}if(o.a==null)o.a=n.gag(q)
n=m.jO(0,new A.ifu(o,this)).gMb()
l.a.d.$1(n)
o.a.c5()},
bc2(d){return this.aA6(d,!1)}}
var z=a.updateTypes(["~()","z(cJ)"])
A.kSf.prototype={
$1(d){var x,w,v,u=this
if(d instanceof B.xP){x=d.ok
x.toString
w=u.a.$ti.m("uP<1>")
v=w.b(x)?w.a(x):null
if(v!=null&&v.Dt$===u.b)u.c.G(0,v)}d.ef(u)},
$S:113}
A.kSg.prototype={
$0(){return this.a.gaA7()},
$S(){return this.a.$ti.m("Y<uP<1>>()")}}
A.kSh.prototype={
$0(){var x=this.a.d
return x==null?null:x.a.c},
$S(){return this.a.$ti.m("1?()")}}
A.lXV.prototype={
$1(d){return!this.b.k(0,d.geh())&&A.pfH(d.geh(),this.c)},
$S(){return this.a.$ti.m("z(uP<1>)")}}
A.lXX.prototype={
$1(d){return this.a.a!==d&&d.geh()!==this.c},
$S(){return this.b.$ti.m("z(uP<1>)")}}
A.lXY.prototype={
$1(d){return d.geh()},
$S(){return this.a.$ti.m("cJ(uP<1>)")}}
A.lXW.prototype={
$1(d){return!this.a.k(0,d)},
$S:72}
A.ifv.prototype={
$1(d){return d.geh().gbD()},
$S(){return this.a.$ti.m("z(uP<1>)")}}
A.ifu.prototype={
$1(d){return d.geh()===this.a.a},
$S(){return this.b.$ti.m("z(uP<1>)")}};(function installTearOffs(){var x=a._static_1,w=a._instance_0u
x(A,"qAG","pXf",1)
var v
w(v=A.bqw.prototype,"gctK","ctL",0)
w(v,"gctM","ctN",0)
w(v,"gcyE","cyF",0)
w(v,"gcyM","cyN",0)})();(function inheritance(){var x=a.inherit,w=a.inheritMany
x(A.iS,B.k)
x(A.coj,B.l)
w(B.d6,[A.kSf,A.lXV,A.lXX,A.lXY,A.lXW,A.ifv,A.ifu])
w(B.dX,[A.kSg,A.kSh])
x(A.eBD,B.a4l)
x(A.bqw,B.a4z)})()
B.cA(b.typeUniverse,JSON.parse('{"iS":{"k":[],"b":[]},"coj":{"l":["iS<1>"]},"bqw":{"X":[]}}'))
var y={o:B.M("e8"),c:B.M("cJ"),y:B.M("qR"),v:B.M("cD"),k:B.M("o<cJ>"),x:B.M("h7"),g:B.M("Zl")}};
(a=>{a["PocluuVNrDeY6sjXoLesejhBEj0="]=a.current})($__dart_deferred_initializers__);