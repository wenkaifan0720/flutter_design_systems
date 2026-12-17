((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
ht(d,e,f,g,h){return new B.LH(h,g,e,f,d,null)},
LH:function LH(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bnr:function bnr(d,e,f,g,h,i,j,k,l){var _=this
_.A=d
_.a8=e
_.al=f
_.b0=g
_.br=h
_.bN=i
_.A$=j
_.dy=k
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=l
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
xP(d,e,f){return new B.cXH(f,d,e,null)},
cXH:function cXH(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
ce7:function ce7(d,e,f,g,h,i,j,k){var _=this
_.A=d
_.a8=e
_.al=f
_.br=_.b0=null
_.bN=1
_.cB=g
_.dK=h
_.A$=i
_.dy=j
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=k
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
kdo:function kdo(d){this.a=d},
kdn:function kdn(d){this.a=d},
kdm:function kdm(d){this.a=d}},E,D
A=c[0]
C=c[2]
B=a.updateHolder(c[320],B)
E=c[347]
D=c[381]
B.LH.prototype={
aK(d){var x=this,w=A.dx(d)
if(w==null)w=C.U
w=new B.bnr(x.e,x.f,x.r,x.w,w,A.aT(),null,new A.be(),A.aT())
w.aI()
w.sbp(null)
return w},
b_(d,e){var x,w=this
y.p.a(e)
e.scIe(w.e)
e.scIc(w.f)
e.scF9(w.r)
e.sNJ(w.w)
x=A.dx(d)
e.sbU(x==null?C.U:x)}}
B.bnr.prototype={
scIe(d){if(d===this.A)return
this.A=d
this.ag()},
scIc(d){if(d==this.a8)return
this.a8=d
this.ag()},
scF9(d){if(d===this.al)return
this.al=d
this.ag()},
sNJ(d){if(d===this.b0)return
this.b0=d
this.ag()},
sbU(d){if(d===this.br)return
this.br=d
this.ag()},
ao9(d){var x=d.b,w=this.b0,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.D(u,x,d.c,1/0)},
aKc(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b0?null:d
x=t.a8
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b0)/x:0}u=Math.max(0,w-t.al)
if(u===0)return null
return t.ao9(d).rl(Math.max(s,e-u),0)},
b1(d){var x=this.A$
x=x==null?null:x.a3(C.aZ,1/0,x.gb8())
return x==null?0:x},
aV(d){var x=this.A$
x=x==null?null:x.a3(C.aw,1/0,x.gaF())
return x==null?0:x},
aT(d){var x=this.A$
x=x==null?null:x.a3(C.bc,Math.max(d,this.b0),x.gbf())
return x==null?0:x},
aZ(d){var x=this.A$
x=x==null?null:x.a3(C.ba,Math.max(d,this.b0),x.gbb())
return x==null?0:x},
aQV(d,e){var x=this.ao9(e),w=d.gc6(),v=d.a3(C.aE,x,w),u=this.aKc(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a3(C.aE,u,w))},
cf(d){var x=this.A$
if(x==null)return new A.E(A.aa(0,d.a,d.b),A.aa(0,d.c,d.d))
return d.aG(this.aQV(x,d).b)},
hn(d,e){var x=this.A$
if(x==null)return null
return x.ii(this.aQV(x,d).a,e)},
bB(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.O.prototype.ga6.call(u))
u.fy=new A.E(A.aa(0,x.a,x.b),A.aa(0,x.c,x.d))
return}x=y.a
t.bo(u.ao9(x.a(A.O.prototype.ga6.call(u))),!0)
w=u.aKc(x.a(A.O.prototype.ga6.call(u)),t.gL().b)
if(w!=null)t.bo(w,!0)
u.fy=x.a(A.O.prototype.ga6.call(u)).aG(t.gL())
v=u.gL().a-t.gL().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.br===C.D&&v<0?v:0,0)},
gaPg(){var x,w=this.A$
if(w!=null)x=w.gL().a>this.gL().a+1e-10||w.gL().b>this.gL().b+1e-10
else x=!1
return x},
J(d,e){var x,w,v,u=this
if(u.gL().gaR(0)||!u.gaPg()){u.bN.sd7(null)
if(!u.gL().gaR(0))u.GK(d,e)
return}x=u.bN
w=u.cx
w===$&&A.q()
v=u.gL()
x.sd7(d.agy(w,e,new A.y(0,0,0+v.a,0+v.b),A.oK.prototype.glb.call(u),x.a))},
zG(d){var x
if(this.gaPg()){x=this.gL()
x=new A.y(0,0,0+x.a,0+x.b)}else x=null
return x},
m(){this.bN.sd7(null)
this.kE()}}
B.cXH.prototype={
aK(d){var x=new B.ce7(this.e,this.f,A.dx(d),C.J,A.aT(),null,new A.be(),A.aT())
x.aI()
x.sbp(null)
return x},
b_(d,e){y.n.a(e)
e.szT(this.e)
e.siL(this.f)
e.sbU(A.dx(d))}}
B.ce7.prototype={
szT(d){if(d===this.A)return
this.A=d
this.ag()},
siL(d){if(d.i(0,this.a8))return
this.a8=d
this.ag()},
sbU(d){if(d==this.al)return
this.al=d
this.ag()},
gawJ(){var x,w=this.cB
w=A.up(w.a,w.b,0)
x=this.bN
w.o5(x,x,1,1)
return w},
av9(d,e){var x,w,v=d.a,u=e.b,t=v>u?Math.min(1,u/v):1
v=d.b
u=e.d
if(v>u)t=Math.min(t,u/v)
x=d.bn(0,t)
w=e.aG(x)
v=this.a8.a_(this.al).a1D(x,new A.y(0,0,0+w.a,0+w.b))
return new A.bA(w,t,new A.p(v.a,v.b))},
cf(d){var x,w=this
if(!(w.A&&w.A$!=null))return w.aJc(d)
x=w.A$
return w.av9(x.a3(C.aE,D.cq,x.gc6()),d).a},
hn(d,e){var x,w,v,u=this
if(!(u.A&&u.A$!=null))return u.ajt(d,e)
x=u.A$.ii(D.cq,e)
if(x==null)return null
w=u.A$
v=u.av9(w.a3(C.aE,D.cq,w.gc6()),d)
return v.c.b+x*v.b},
bB(){var x,w,v,u,t=this,s=t.A$
if(t.A&&s!=null){s.bo(D.cq,!0)
x=t.av9(s.gL(),y.a.a(A.O.prototype.ga6.call(t)))
t.fy=x.a
t.bN=x.b
t.cB=x.c}else{t.pa()
t.bN=1
t.cB=C.J}w=new B.kdo(t)
v=s==null
t.b0=w.$1(v?null:s.wF(C.aN,!0))
t.br=w.$1(v?null:s.wF(C.h_,!0))
for(u=t.d;u!=null;u=u.gdD())if(u instanceof E.bo0){u.A=t
break}},
ib(d){var x=this
if(!(x.A&&x.A$!=null))return x.Vn(d)
return d===C.aN?x.b0:x.br},
J(d,e){var x,w,v=this,u=v.A$
if(u==null)return
x=v.A
if(!x||v.bN===1){v.dK.sd7(null)
d.f_(u,e.au(0,v.cB))
return}x=v.dK
w=v.cx
w===$&&A.q()
x.sd7(d.yS(w,e,v.gawJ(),new B.kdn(u),x.a))},
cM(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.Kk(d,e)
return d.zo(new B.kdm(x),e,x.gawJ())},
iM(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.aJb(d,e)
e.j0(x.gawJ())},
m(){this.dK.sd7(null)
this.kE()}}
var z=a.updateTypes(["r(r)"])
B.kdo.prototype={
$1(d){var x
if(d==null)x=null
else{x=this.a
x=x.cB.b+d*x.bN}return x},
$S:487}
B.kdn.prototype={
$2(d,e){return d.f_(this.a,e)},
$S:69}
B.kdm.prototype={
$2(d,e){return this.a.A$.df(d,e)},
$S:24};(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bnr.prototype,"gb8","b1",0)
x(w,"gaF","aV",0)
x(w,"gbf","aT",0)
x(w,"gbb","aZ",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(A.ba,[B.LH,B.cXH])
w(B.bnr,A.oK)
w(B.ce7,A.jU)
w(B.kdo,A.d7)
x(A.dV,[B.kdn,B.kdm])})()
A.cz(b.typeUniverse,JSON.parse('{"LH":{"ba":[],"aU":[],"b":[]},"bnr":{"I":[],"bI":["I"],"O":[],"aY":[]},"cXH":{"ba":[],"aU":[],"b":[]},"ce7":{"I":[],"bI":["I"],"O":[],"aY":[]}}'))
var y={a:A.L("D"),d:A.L("e9"),p:A.L("bnr"),n:A.L("ce7")}};
(a=>{a["4mgV/o9z51lXBMaocfUIzwoWWzs="]=a.current})($__dart_deferred_initializers__);