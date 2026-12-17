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
_.ak=f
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
xP(d,e,f){return new B.cXG(f,d,e,null)},
cXG:function cXG(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
ce7:function ce7(d,e,f,g,h,i,j,k){var _=this
_.A=d
_.a8=e
_.ak=f
_.br=_.b0=null
_.bN=1
_.cB=g
_.dJ=h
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
kdn:function kdn(d){this.a=d},
kdm:function kdm(d){this.a=d},
kdl:function kdl(d){this.a=d}},E,D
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
e.scIf(w.e)
e.scId(w.f)
e.scFa(w.r)
e.sNQ(w.w)
x=A.dx(d)
e.sbU(x==null?C.U:x)}}
B.bnr.prototype={
scIf(d){if(d===this.A)return
this.A=d
this.ag()},
scId(d){if(d==this.a8)return
this.a8=d
this.ag()},
scFa(d){if(d===this.ak)return
this.ak=d
this.ag()},
sNQ(d){if(d===this.b0)return
this.b0=d
this.ag()},
sbU(d){if(d===this.br)return
this.br=d
this.ag()},
aoe(d){var x=d.b,w=this.b0,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.D(u,x,d.c,1/0)},
aKh(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b0?null:d
x=t.a8
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b0)/x:0}u=Math.max(0,w-t.ak)
if(u===0)return null
return t.aoe(d).rj(Math.max(s,e-u),0)},
b1(d){var x=this.A$
x=x==null?null:x.a2(C.aZ,1/0,x.gb8())
return x==null?0:x},
aV(d){var x=this.A$
x=x==null?null:x.a2(C.aw,1/0,x.gaF())
return x==null?0:x},
aT(d){var x=this.A$
x=x==null?null:x.a2(C.bc,Math.max(d,this.b0),x.gbf())
return x==null?0:x},
aZ(d){var x=this.A$
x=x==null?null:x.a2(C.ba,Math.max(d,this.b0),x.gbb())
return x==null?0:x},
aQZ(d,e){var x=this.aoe(e),w=d.gc5(),v=d.a2(C.aE,x,w),u=this.aKh(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a2(C.aE,u,w))},
ce(d){var x=this.A$
if(x==null)return new A.E(A.aa(0,d.a,d.b),A.aa(0,d.c,d.d))
return d.aG(this.aQZ(x,d).b)},
hp(d,e){var x=this.A$
if(x==null)return null
return x.ii(this.aQZ(x,d).a,e)},
bB(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.O.prototype.ga6.call(u))
u.fy=new A.E(A.aa(0,x.a,x.b),A.aa(0,x.c,x.d))
return}x=y.a
t.bo(u.aoe(x.a(A.O.prototype.ga6.call(u))),!0)
w=u.aKh(x.a(A.O.prototype.ga6.call(u)),t.gL().b)
if(w!=null)t.bo(w,!0)
u.fy=x.a(A.O.prototype.ga6.call(u)).aG(t.gL())
v=u.gL().a-t.gL().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.br===C.D&&v<0?v:0,0)},
gaPk(){var x,w=this.A$
if(w!=null)x=w.gL().a>this.gL().a+1e-10||w.gL().b>this.gL().b+1e-10
else x=!1
return x},
J(d,e){var x,w,v,u=this
if(u.gL().gaR(0)||!u.gaPk()){u.bN.sd7(null)
if(!u.gL().gaR(0))u.GT(d,e)
return}x=u.bN
w=u.cx
w===$&&A.q()
v=u.gL()
x.sd7(d.agC(w,e,new A.y(0,0,0+v.a,0+v.b),A.oK.prototype.glc.call(u),x.a))},
zO(d){var x
if(this.gaPk()){x=this.gL()
x=new A.y(0,0,0+x.a,0+x.b)}else x=null
return x},
m(){this.bN.sd7(null)
this.kF()}}
B.cXG.prototype={
aK(d){var x=new B.ce7(this.e,this.f,A.dx(d),C.J,A.aT(),null,new A.be(),A.aT())
x.aI()
x.sbp(null)
return x},
b_(d,e){y.n.a(e)
e.sA_(this.e)
e.siM(this.f)
e.sbU(A.dx(d))}}
B.ce7.prototype={
sA_(d){if(d===this.A)return
this.A=d
this.ag()},
siM(d){if(d.i(0,this.a8))return
this.a8=d
this.ag()},
sbU(d){if(d==this.ak)return
this.ak=d
this.ag()},
gawN(){var x,w=this.cB
w=A.up(w.a,w.b,0)
x=this.bN
w.o1(x,x,1,1)
return w},
avc(d,e){var x,w,v=d.a,u=e.b,t=v>u?Math.min(1,u/v):1
v=d.b
u=e.d
if(v>u)t=Math.min(t,u/v)
x=d.bn(0,t)
w=e.aG(x)
v=this.a8.a_(this.ak).a1G(x,new A.y(0,0,0+w.a,0+w.b))
return new A.bA(w,t,new A.p(v.a,v.b))},
ce(d){var x,w=this
if(!(w.A&&w.A$!=null))return w.aJh(d)
x=w.A$
return w.avc(x.a2(C.aE,D.cq,x.gc5()),d).a},
hp(d,e){var x,w,v,u=this
if(!(u.A&&u.A$!=null))return u.ajx(d,e)
x=u.A$.ii(D.cq,e)
if(x==null)return null
w=u.A$
v=u.avc(w.a2(C.aE,D.cq,w.gc5()),d)
return v.c.b+x*v.b},
bB(){var x,w,v,u,t=this,s=t.A$
if(t.A&&s!=null){s.bo(D.cq,!0)
x=t.avc(s.gL(),y.a.a(A.O.prototype.ga6.call(t)))
t.fy=x.a
t.bN=x.b
t.cB=x.c}else{t.p6()
t.bN=1
t.cB=C.J}w=new B.kdn(t)
v=s==null
t.b0=w.$1(v?null:s.wK(C.aN,!0))
t.br=w.$1(v?null:s.wK(C.h_,!0))
for(u=t.d;u!=null;u=u.gdC())if(u instanceof E.bo0){u.A=t
break}},
ib(d){var x=this
if(!(x.A&&x.A$!=null))return x.Vq(d)
return d===C.aN?x.b0:x.br},
J(d,e){var x,w,v=this,u=v.A$
if(u==null)return
x=v.A
if(!x||v.bN===1){v.dJ.sd7(null)
d.f_(u,e.au(0,v.cB))
return}x=v.dJ
w=v.cx
w===$&&A.q()
x.sd7(d.z_(w,e,v.gawN(),new B.kdm(u),x.a))},
cM(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.Kv(d,e)
return d.zw(new B.kdl(x),e,x.gawN())},
iN(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.aJg(d,e)
e.j1(x.gawN())},
m(){this.dJ.sd7(null)
this.kF()}}
var z=a.updateTypes(["r(r)"])
B.kdn.prototype={
$1(d){var x
if(d==null)x=null
else{x=this.a
x=x.cB.b+d*x.bN}return x},
$S:487}
B.kdm.prototype={
$2(d,e){return d.f_(this.a,e)},
$S:69}
B.kdl.prototype={
$2(d,e){return this.a.A$.df(d,e)},
$S:24};(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bnr.prototype,"gb8","b1",0)
x(w,"gaF","aV",0)
x(w,"gbf","aT",0)
x(w,"gbb","aZ",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(A.ba,[B.LH,B.cXG])
w(B.bnr,A.oK)
w(B.ce7,A.jU)
w(B.kdn,A.d7)
x(A.dV,[B.kdm,B.kdl])})()
A.cz(b.typeUniverse,JSON.parse('{"LH":{"ba":[],"aU":[],"b":[]},"bnr":{"I":[],"bI":["I"],"O":[],"aY":[]},"cXG":{"ba":[],"aU":[],"b":[]},"ce7":{"I":[],"bI":["I"],"O":[],"aY":[]}}'))
var y={a:A.L("D"),d:A.L("e9"),p:A.L("bnr"),n:A.L("ce7")}};
(a=>{a["1DGmCR8bXhk1v8BKfg/t0qd9FUI="]=a.current})($__dart_deferred_initializers__);