((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
hs(d,e,f,g,h){return new B.LC(h,g,e,f,d,null)},
LC:function LC(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bn3:function bn3(d,e,f,g,h,i,j,k,l){var _=this
_.A=d
_.a9=e
_.ak=f
_.b0=g
_.bp=h
_.bM=i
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
xN(d,e,f){return new B.cWQ(f,d,e,null)},
cWQ:function cWQ(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
ccX:function ccX(d,e,f,g,h,i,j,k){var _=this
_.A=d
_.a9=e
_.ak=f
_.bp=_.b0=null
_.bM=1
_.cF=g
_.dO=h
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
kco:function kco(d){this.a=d},
kcn:function kcn(d){this.a=d},
kcm:function kcm(d){this.a=d}},E,D
A=c[0]
C=c[2]
B=a.updateHolder(c[321],B)
E=c[347]
D=c[381]
B.LC.prototype={
aK(d){var x=this,w=A.dv(d)
if(w==null)w=C.U
w=new B.bn3(x.e,x.f,x.r,x.w,w,A.aT(),null,new A.bf(),A.aT())
w.aJ()
w.sbq(null)
return w},
b_(d,e){var x,w=this
y.p.a(e)
e.scHI(w.e)
e.scHG(w.f)
e.scEE(w.r)
e.sNK(w.w)
x=A.dv(d)
e.sbU(x==null?C.U:x)}}
B.bn3.prototype={
scHI(d){if(d===this.A)return
this.A=d
this.ag()},
scHG(d){if(d==this.a9)return
this.a9=d
this.ag()},
scEE(d){if(d===this.ak)return
this.ak=d
this.ag()},
sNK(d){if(d===this.b0)return
this.b0=d
this.ag()},
sbU(d){if(d===this.bp)return
this.bp=d
this.ag()},
ao5(d){var x=d.b,w=this.b0,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.D(u,x,d.c,1/0)},
aK4(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b0?null:d
x=t.a9
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b0)/x:0}u=Math.max(0,w-t.ak)
if(u===0)return null
return t.ao5(d).rj(Math.max(s,e-u),0)},
b1(d){var x=this.A$
x=x==null?null:x.a1(C.aZ,1/0,x.gb8())
return x==null?0:x},
aU(d){var x=this.A$
x=x==null?null:x.a1(C.aw,1/0,x.gaE())
return x==null?0:x},
aT(d){var x=this.A$
x=x==null?null:x.a1(C.bc,Math.max(d,this.b0),x.gbe())
return x==null?0:x},
aZ(d){var x=this.A$
x=x==null?null:x.a1(C.ba,Math.max(d,this.b0),x.gbb())
return x==null?0:x},
aQK(d,e){var x=this.ao5(e),w=d.gc5(),v=d.a1(C.aE,x,w),u=this.aK4(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a1(C.aE,u,w))},
ce(d){var x=this.A$
if(x==null)return new A.E(A.aa(0,d.a,d.b),A.aa(0,d.c,d.d))
return d.aG(this.aQK(x,d).b)},
hp(d,e){var x=this.A$
if(x==null)return null
return x.ih(this.aQK(x,d).a,e)},
bB(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.P.prototype.ga6.call(u))
u.fy=new A.E(A.aa(0,x.a,x.b),A.aa(0,x.c,x.d))
return}x=y.a
t.bn(u.ao5(x.a(A.P.prototype.ga6.call(u))),!0)
w=u.aK4(x.a(A.P.prototype.ga6.call(u)),t.gL().b)
if(w!=null)t.bn(w,!0)
u.fy=x.a(A.P.prototype.ga6.call(u)).aG(t.gL())
v=u.gL().a-t.gL().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.bp===C.D&&v<0?v:0,0)},
gaP5(){var x,w=this.A$
if(w!=null)x=w.gL().a>this.gL().a+1e-10||w.gL().b>this.gL().b+1e-10
else x=!1
return x},
J(d,e){var x,w,v,u=this
if(u.gL().gaR(0)||!u.gaP5()){u.bM.sd7(null)
if(!u.gL().gaR(0))u.GO(d,e)
return}x=u.bM
w=u.cx
w===$&&A.q()
v=u.gL()
x.sd7(d.agt(w,e,new A.y(0,0,0+v.a,0+v.b),A.oK.prototype.gla.call(u),x.a))},
zO(d){var x
if(this.gaP5()){x=this.gL()
x=new A.y(0,0,0+x.a,0+x.b)}else x=null
return x},
m(){this.bM.sd7(null)
this.kE()}}
B.cWQ.prototype={
aK(d){var x=new B.ccX(this.e,this.f,A.dv(d),C.L,A.aT(),null,new A.bf(),A.aT())
x.aJ()
x.sbq(null)
return x},
b_(d,e){y.n.a(e)
e.szY(this.e)
e.siL(this.f)
e.sbU(A.dv(d))}}
B.ccX.prototype={
szY(d){if(d===this.A)return
this.A=d
this.ag()},
siL(d){if(d.i(0,this.a9))return
this.a9=d
this.ag()},
sbU(d){if(d==this.ak)return
this.ak=d
this.ag()},
gawD(){var x,w=this.cF
w=A.uo(w.a,w.b,0)
x=this.bM
w.o1(x,x,1,1)
return w},
av2(d,e){var x,w,v=d.a,u=e.b,t=v>u?Math.min(1,u/v):1
v=d.b
u=e.d
if(v>u)t=Math.min(t,u/v)
x=d.bo(0,t)
w=e.aG(x)
v=this.a9.a_(this.ak).a1x(x,new A.y(0,0,0+w.a,0+w.b))
return new A.bC(w,t,new A.p(v.a,v.b))},
ce(d){var x,w=this
if(!(w.A&&w.A$!=null))return w.aJ4(d)
x=w.A$
return w.av2(x.a1(C.aE,D.cq,x.gc5()),d).a},
hp(d,e){var x,w,v,u=this
if(!(u.A&&u.A$!=null))return u.ajp(d,e)
x=u.A$.ih(D.cq,e)
if(x==null)return null
w=u.A$
v=u.av2(w.a1(C.aE,D.cq,w.gc5()),d)
return v.c.b+x*v.b},
bB(){var x,w,v,u,t=this,s=t.A$
if(t.A&&s!=null){s.bn(D.cq,!0)
x=t.av2(s.gL(),y.a.a(A.P.prototype.ga6.call(t)))
t.fy=x.a
t.bM=x.b
t.cF=x.c}else{t.p5()
t.bM=1
t.cF=C.L}w=new B.kco(t)
v=s==null
t.b0=w.$1(v?null:s.wK(C.aN,!0))
t.bp=w.$1(v?null:s.wK(C.fZ,!0))
for(u=t.d;u!=null;u=u.gdF())if(u instanceof E.bnD){u.A=t
break}},
ia(d){var x=this
if(!(x.A&&x.A$!=null))return x.Vk(d)
return d===C.aN?x.b0:x.bp},
J(d,e){var x,w,v=this,u=v.A$
if(u==null)return
x=v.A
if(!x||v.bM===1){v.dO.sd7(null)
d.eZ(u,e.av(0,v.cF))
return}x=v.dO
w=v.cx
w===$&&A.q()
x.sd7(d.z_(w,e,v.gawD(),new B.kcn(u),x.a))},
cM(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.Kq(d,e)
return d.zw(new B.kcm(x),e,x.gawD())},
iM(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.aJ3(d,e)
e.j1(x.gawD())},
m(){this.dO.sd7(null)
this.kE()}}
var z=a.updateTypes(["r(r)"])
B.kco.prototype={
$1(d){var x
if(d==null)x=null
else{x=this.a
x=x.cF.b+d*x.bM}return x},
$S:435}
B.kcn.prototype={
$2(d,e){return d.eZ(this.a,e)},
$S:67}
B.kcm.prototype={
$2(d,e){return this.a.A$.df(d,e)},
$S:24};(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bn3.prototype,"gb8","b1",0)
x(w,"gaE","aU",0)
x(w,"gbe","aT",0)
x(w,"gbb","aZ",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(A.bb,[B.LC,B.cWQ])
w(B.bn3,A.oK)
w(B.ccX,A.jT)
w(B.kco,A.d6)
x(A.dV,[B.kcn,B.kcm])})()
A.cy(b.typeUniverse,JSON.parse('{"LC":{"bb":[],"aV":[],"b":[]},"bn3":{"I":[],"bJ":["I"],"P":[],"aY":[]},"cWQ":{"bb":[],"aV":[],"b":[]},"ccX":{"I":[],"bJ":["I"],"P":[],"aY":[]}}'))
var y={a:A.L("D"),d:A.L("e9"),p:A.L("bn3"),n:A.L("ccX")}};
(a=>{a["UdXZciflGXjYSA5Eueo2BLbBbxk="]=a.current})($__dart_deferred_initializers__);