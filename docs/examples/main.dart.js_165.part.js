((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
hH(d,e,f,g,h){return new B.MI(h,g,e,f,d,null)},
MI:function MI(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bqh:function bqh(d,e,f,g,h,i,j,k,l){var _=this
_.A=d
_.a8=e
_.al=f
_.b2=g
_.bt=h
_.bQ=i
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
yf(d,e,f){return new B.d_S(f,d,e,null)},
d_S:function d_S(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
chD:function chD(d,e,f,g,h,i,j,k){var _=this
_.A=d
_.a8=e
_.al=f
_.bt=_.b2=null
_.bQ=1
_.cF=g
_.dR=h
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
kpv:function kpv(d){this.a=d},
kpu:function kpu(d){this.a=d},
kpt:function kpt(d){this.a=d}},E,D
A=c[0]
C=c[2]
B=a.updateHolder(c[307],B)
E=c[330]
D=c[369]
B.MI.prototype={
aL(d){var x=this,w=A.dw(d)
if(w==null)w=C.U
w=new B.bqh(x.e,x.f,x.r,x.w,w,A.aU(),null,new A.bg(),A.aU())
w.aK()
w.sbr(null)
return w},
aZ(d,e){var x,w=this
y.p.a(e)
e.scOS(w.e)
e.scOQ(w.f)
e.scLG(w.r)
e.sON(w.w)
x=A.dw(d)
e.sbW(x==null?C.U:x)}}
B.bqh.prototype={
scOS(d){if(d===this.A)return
this.A=d
this.af()},
scOQ(d){if(d==this.a8)return
this.a8=d
this.af()},
scLG(d){if(d===this.al)return
this.al=d
this.af()},
sON(d){if(d===this.b2)return
this.b2=d
this.af()},
sbW(d){if(d===this.bt)return
this.bt=d
this.af()},
apU(d){var x=d.b,w=this.b2,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.B(u,x,d.c,1/0)},
aMa(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b2?null:d
x=t.a8
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b2)/x:0}u=Math.max(0,w-t.al)
if(u===0)return null
return t.apU(d).t5(Math.max(s,e-u),0)},
b_(d){var x=this.A$
x=x==null?null:x.a0(C.aT,1/0,x.gb1())
return x==null?0:x},
aS(d){var x=this.A$
x=x==null?null:x.a0(C.au,1/0,x.gaA())
return x==null?0:x},
aQ(d){var x=this.A$
x=x==null?null:x.a0(C.bd,Math.max(d,this.b2),x.gbd())
return x==null?0:x},
aW(d){var x=this.A$
x=x==null?null:x.a0(C.ba,Math.max(d,this.b2),x.gb9())
return x==null?0:x},
aSW(d,e){var x=this.apU(e),w=d.gc4(),v=d.a0(C.aE,x,w),u=this.aMa(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a0(C.aE,u,w))},
c8(d){var x=this.A$
if(x==null)return new A.D(A.ab(0,d.a,d.b),A.ab(0,d.c,d.d))
return d.aE(this.aSW(x,d).b)},
fR(d,e){var x=this.A$
if(x==null)return null
return x.hS(this.aSW(x,d).a,e)},
by(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.P.prototype.ga6.call(u))
u.fy=new A.D(A.ab(0,x.a,x.b),A.ab(0,x.c,x.d))
return}x=y.a
t.bk(u.apU(x.a(A.P.prototype.ga6.call(u))),!0)
w=u.aMa(x.a(A.P.prototype.ga6.call(u)),t.gM().b)
if(w!=null)t.bk(w,!0)
u.fy=x.a(A.P.prototype.ga6.call(u)).aE(t.gM())
v=u.gM().a-t.gM().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.bt===C.E&&v<0?v:0,0)},
gaRg(){var x,w=this.A$
if(w!=null)x=w.gM().a>this.gM().a+1e-10||w.gM().b>this.gM().b+1e-10
else x=!1
return x},
J(d,e){var x,w,v,u=this
if(u.gM().gaU(0)||!u.gaRg()){u.bQ.sdh(null)
if(!u.gM().gaU(0))u.HE(d,e)
return}x=u.bQ
w=u.cx
w===$&&A.q()
v=u.gM()
x.sdh(d.ai2(w,e,new A.z(0,0,0+v.a,0+v.b),A.oZ.prototype.glu.call(u),x.a))},
Ap(d){var x
if(this.gaRg()){x=this.gM()
x=new A.z(0,0,0+x.a,0+x.b)}else x=null
return x},
m(){this.bQ.sdh(null)
this.kL()}}
B.d_S.prototype={
aL(d){var x=new B.chD(this.e,this.f,A.dw(d),C.K,A.aU(),null,new A.bg(),A.aU())
x.aK()
x.sbr(null)
return x},
aZ(d,e){y.n.a(e)
e.sxX(this.e)
e.siT(this.f)
e.sbW(A.dw(d))}}
B.chD.prototype={
sxX(d){if(d===this.A)return
this.A=d
this.af()},
siT(d){if(d.j(0,this.a8))return
this.a8=d
this.af()},
sbW(d){if(d==this.al)return
this.al=d
this.af()},
gayE(){var x,w=this.cF
w=A.uR(w.a,w.b,0)
x=this.bQ
w.os(x,x,1,1)
return w},
ax3(d,e){var x,w,v=d.a,u=e.b,t=v>u?Math.min(1,u/v):1
v=d.b
u=e.d
if(v>u)t=Math.min(t,u/v)
x=d.bp(0,t)
w=e.aE(x)
v=this.a8.a2(this.al).Ul(x,new A.z(0,0,0+w.a,0+w.b))
return new A.bD(w,t,new A.p(v.a,v.b))},
c8(d){var x,w=this
if(!(w.A&&w.A$!=null))return w.aLa(d)
x=w.A$
return w.ax3(x.a0(C.aE,D.cb,x.gc4()),d).a},
fR(d,e){var x,w,v,u=this
if(!(u.A&&u.A$!=null))return u.al5(d,e)
x=u.A$.hS(D.cb,e)
if(x==null)return null
w=u.A$
v=u.ax3(w.a0(C.aE,D.cb,w.gc4()),d)
return v.c.b+x*v.b},
by(){var x,w,v,u,t=this,s=t.A$
if(t.A&&s!=null){s.bk(D.cb,!0)
x=t.ax3(s.gM(),y.a.a(A.P.prototype.ga6.call(t)))
t.fy=x.a
t.bQ=x.b
t.cF=x.c}else{t.pH()
t.bQ=1
t.cF=C.K}w=new B.kpv(t)
v=s==null
t.b2=w.$1(v?null:s.rP(C.aO,!0))
t.bt=w.$1(v?null:s.rP(C.hf,!0))
for(u=t.d;u!=null;u=u.gdI())if(u instanceof E.bqT){u.A=t
break}},
hV(d){var x=this
if(!(x.A&&x.A$!=null))return x.WA(d)
return d===C.aO?x.b2:x.bt},
J(d,e){var x,w,v=this,u=v.A$
if(u==null)return
x=v.A
if(!x||v.bQ===1){v.dR.sdh(null)
d.f5(u,e.aw(0,v.cF))
return}x=v.dR
w=v.cx
w===$&&A.q()
x.sdh(d.zD(w,e,v.gayE(),new B.kpu(u),x.a))},
cP(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.Ll(d,e)
return d.Ab(new B.kpt(x),e,x.gayE())},
iZ(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.aL9(d,e)
e.jb(x.gayE())},
m(){this.dR.sdh(null)
this.kL()}}
var z=a.updateTypes(["t(t)"])
B.kpv.prototype={
$1(d){var x
if(d==null)x=null
else{x=this.a
x=x.cF.b+d*x.bQ}return x},
$S:511}
B.kpu.prototype={
$2(d,e){return d.f5(this.a,e)},
$S:72}
B.kpt.prototype={
$2(d,e){return this.a.A$.dr(d,e)},
$S:23};(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bqh.prototype,"gb1","b_",0)
x(w,"gaA","aS",0)
x(w,"gbd","aQ",0)
x(w,"gb9","aW",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(A.be,[B.MI,B.d_S])
w(B.bqh,A.oZ)
w(B.chD,A.kF)
w(B.kpv,A.dc)
x(A.dX,[B.kpu,B.kpt])})()
A.cF(b.typeUniverse,JSON.parse('{"MI":{"be":[],"aV":[],"b":[]},"bqh":{"I":[],"bK":["I"],"P":[],"aY":[]},"d_S":{"be":[],"aV":[],"b":[]},"chD":{"I":[],"bK":["I"],"P":[],"aY":[]}}'))
var y={a:A.L("B"),d:A.L("e6"),p:A.L("bqh"),n:A.L("chD")}};
(a=>{a["qcvFeZGNKK4EF5DTSy/uKHYq8EU="]=a.current})($__dart_deferred_initializers__);