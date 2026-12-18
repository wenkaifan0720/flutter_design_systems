((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
hs(d,e,f,g,h){return new B.LG(h,g,e,f,d,null)},
LG:function LG(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bnx:function bnx(d,e,f,g,h,i,j,k,l){var _=this
_.A=d
_.a8=e
_.al=f
_.b1=g
_.bs=h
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
xP(d,e,f){return new B.cXS(f,d,e,null)},
cXS:function cXS(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
ceb:function ceb(d,e,f,g,h,i,j,k){var _=this
_.A=d
_.a8=e
_.al=f
_.bs=_.b1=null
_.bN=1
_.cC=g
_.dM=h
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
kdX:function kdX(d){this.a=d},
kdW:function kdW(d){this.a=d},
kdV:function kdV(d){this.a=d}},E,D
A=c[0]
C=c[2]
B=a.updateHolder(c[321],B)
E=c[348]
D=c[382]
B.LG.prototype={
aJ(d){var x=this,w=A.dx(d)
if(w==null)w=C.U
w=new B.bnx(x.e,x.f,x.r,x.w,w,A.aR(),null,new A.bc(),A.aR())
w.aI()
w.sbq(null)
return w},
b_(d,e){var x,w=this
y.p.a(e)
e.scIw(w.e)
e.scIu(w.f)
e.scFr(w.r)
e.sNL(w.w)
x=A.dx(d)
e.sbU(x==null?C.U:x)}}
B.bnx.prototype={
scIw(d){if(d===this.A)return
this.A=d
this.af()},
scIu(d){if(d==this.a8)return
this.a8=d
this.af()},
scFr(d){if(d===this.al)return
this.al=d
this.af()},
sNL(d){if(d===this.b1)return
this.b1=d
this.af()},
sbU(d){if(d===this.bs)return
this.bs=d
this.af()},
aod(d){var x=d.b,w=this.b1,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.C(u,x,d.c,1/0)},
aKm(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b1?null:d
x=t.a8
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b1)/x:0}u=Math.max(0,w-t.al)
if(u===0)return null
return t.aod(d).rp(Math.max(s,e-u),0)},
b0(d){var x=this.A$
x=x==null?null:x.a0(C.aU,1/0,x.gb2())
return x==null?0:x},
aU(d){var x=this.A$
x=x==null?null:x.a0(C.at,1/0,x.gaB())
return x==null?0:x},
aP(d){var x=this.A$
x=x==null?null:x.a0(C.bd,Math.max(d,this.b1),x.gbf())
return x==null?0:x},
aW(d){var x=this.A$
x=x==null?null:x.a0(C.ba,Math.max(d,this.b1),x.gba())
return x==null?0:x},
aR6(d,e){var x=this.aod(e),w=d.gc1(),v=d.a0(C.aC,x,w),u=this.aKm(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a0(C.aC,u,w))},
c9(d){var x=this.A$
if(x==null)return new A.E(A.aa(0,d.a,d.b),A.aa(0,d.c,d.d))
return d.aF(this.aR6(x,d).b)},
fO(d,e){var x=this.A$
if(x==null)return null
return x.hO(this.aR6(x,d).a,e)},
bA(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.O.prototype.ga6.call(u))
u.fy=new A.E(A.aa(0,x.a,x.b),A.aa(0,x.c,x.d))
return}x=y.a
t.bl(u.aod(x.a(A.O.prototype.ga6.call(u))),!0)
w=u.aKm(x.a(A.O.prototype.ga6.call(u)),t.gM().b)
if(w!=null)t.bl(w,!0)
u.fy=x.a(A.O.prototype.ga6.call(u)).aF(t.gM())
v=u.gM().a-t.gM().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.bs===C.D&&v<0?v:0,0)},
gaPr(){var x,w=this.A$
if(w!=null)x=w.gM().a>this.gM().a+1e-10||w.gM().b>this.gM().b+1e-10
else x=!1
return x},
J(d,e){var x,w,v,u=this
if(u.gM().gaT(0)||!u.gaPr()){u.bN.sd7(null)
if(!u.gM().gaT(0))u.GL(d,e)
return}x=u.bN
w=u.cx
w===$&&A.q()
v=u.gM()
x.sd7(d.agz(w,e,new A.y(0,0,0+v.a,0+v.b),A.oJ.prototype.glc.call(u),x.a))},
zG(d){var x
if(this.gaPr()){x=this.gM()
x=new A.y(0,0,0+x.a,0+x.b)}else x=null
return x},
m(){this.bN.sd7(null)
this.kF()}}
B.cXS.prototype={
aJ(d){var x=new B.ceb(this.e,this.f,A.dx(d),C.J,A.aR(),null,new A.bc(),A.aR())
x.aI()
x.sbq(null)
return x},
b_(d,e){y.n.a(e)
e.szT(this.e)
e.siL(this.f)
e.sbU(A.dx(d))}}
B.ceb.prototype={
szT(d){if(d===this.A)return
this.A=d
this.af()},
siL(d){if(d.i(0,this.a8))return
this.a8=d
this.af()},
sbU(d){if(d==this.al)return
this.al=d
this.af()},
gawT(){var x,w=this.cC
w=A.uq(w.a,w.b,0)
x=this.bN
w.o5(x,x,1,1)
return w},
avk(d,e){var x,w,v=d.a,u=e.b,t=v>u?Math.min(1,u/v):1
v=d.b
u=e.d
if(v>u)t=Math.min(t,u/v)
x=d.bp(0,t)
w=e.aF(x)
v=this.a8.a1(this.al).a1D(x,new A.y(0,0,0+w.a,0+w.b))
return new A.bz(w,t,new A.p(v.a,v.b))},
c9(d){var x,w=this
if(!(w.A&&w.A$!=null))return w.aJm(d)
x=w.A$
return w.avk(x.a0(C.aC,D.cb,x.gc1()),d).a},
fO(d,e){var x,w,v,u=this
if(!(u.A&&u.A$!=null))return u.aju(d,e)
x=u.A$.hO(D.cb,e)
if(x==null)return null
w=u.A$
v=u.avk(w.a0(C.aC,D.cb,w.gc1()),d)
return v.c.b+x*v.b},
bA(){var x,w,v,u,t=this,s=t.A$
if(t.A&&s!=null){s.bl(D.cb,!0)
x=t.avk(s.gM(),y.a.a(A.O.prototype.ga6.call(t)))
t.fy=x.a
t.bN=x.b
t.cC=x.c}else{t.pa()
t.bN=1
t.cC=C.J}w=new B.kdX(t)
v=s==null
t.b1=w.$1(v?null:s.r6(C.aN,!0))
t.bs=w.$1(v?null:s.r6(C.h_,!0))
for(u=t.d;u!=null;u=u.gdD())if(u instanceof E.bo6){u.A=t
break}},
hR(d){var x=this
if(!(x.A&&x.A$!=null))return x.Vo(d)
return d===C.aN?x.b1:x.bs},
J(d,e){var x,w,v=this,u=v.A$
if(u==null)return
x=v.A
if(!x||v.bN===1){v.dM.sd7(null)
d.f_(u,e.av(0,v.cC))
return}x=v.dM
w=v.cx
w===$&&A.q()
x.sd7(d.yS(w,e,v.gawT(),new B.kdW(u),x.a))},
cM(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.Kl(d,e)
return d.zo(new B.kdV(x),e,x.gawT())},
iM(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.aJl(d,e)
e.j0(x.gawT())},
m(){this.dM.sd7(null)
this.kF()}}
var z=a.updateTypes(["r(r)"])
B.kdX.prototype={
$1(d){var x
if(d==null)x=null
else{x=this.a
x=x.cC.b+d*x.bN}return x},
$S:488}
B.kdW.prototype={
$2(d,e){return d.f_(this.a,e)},
$S:67}
B.kdV.prototype={
$2(d,e){return this.a.A$.df(d,e)},
$S:24};(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bnx.prototype,"gb2","b0",0)
x(w,"gaB","aU",0)
x(w,"gbf","aP",0)
x(w,"gba","aW",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(A.ba,[B.LG,B.cXS])
w(B.bnx,A.oJ)
w(B.ceb,A.jU)
w(B.kdX,A.d8)
x(A.dV,[B.kdW,B.kdV])})()
A.cz(b.typeUniverse,JSON.parse('{"LG":{"ba":[],"aT":[],"b":[]},"bnx":{"I":[],"bI":["I"],"O":[],"aY":[]},"cXS":{"ba":[],"aT":[],"b":[]},"ceb":{"I":[],"bI":["I"],"O":[],"aY":[]}}'))
var y={a:A.L("C"),d:A.L("e1"),p:A.L("bnx"),n:A.L("ceb")}};
(a=>{a["dcO7en177nN+uwxIlHBxTtMT0cw="]=a.current})($__dart_deferred_initializers__);