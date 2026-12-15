((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
hh(d,e,f,g,h){return new B.KN(h,g,e,f,d,null)},
KN:function KN(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
biY:function biY(d,e,f,g,h,i,j,k,l){var _=this
_.A=d
_.aa=e
_.ak=f
_.b_=g
_.bo=h
_.bP=i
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
xp(d,e,f){return new B.cQL(f,d,e,null)},
cQL:function cQL(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
c7l:function c7l(d,e,f,g,h,i,j,k){var _=this
_.A=d
_.aa=e
_.ak=f
_.bo=_.b_=null
_.bP=1
_.cD=g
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
jTI:function jTI(d){this.a=d},
jTH:function jTH(d){this.a=d},
jTG:function jTG(d){this.a=d}},E,D
A=c[0]
C=c[2]
B=a.updateHolder(c[324],B)
E=c[338]
D=c[372]
B.KN.prototype={
aJ(d){var x=this,w=A.dt(d)
if(w==null)w=C.U
w=new B.biY(x.e,x.f,x.r,x.w,w,A.aS(),null,new A.be(),A.aS())
w.aI()
w.sbr(null)
return w},
aY(d,e){var x,w=this
y.p.a(e)
e.scDE(w.e)
e.scDC(w.f)
e.scAD(w.r)
e.sNa(w.w)
x=A.dt(d)
e.sbV(x==null?C.U:x)}}
B.biY.prototype={
scDE(d){if(d===this.A)return
this.A=d
this.af()},
scDC(d){if(d==this.aa)return
this.aa=d
this.af()},
scAD(d){if(d===this.ak)return
this.ak=d
this.af()},
sNa(d){if(d===this.b_)return
this.b_=d
this.af()},
sbV(d){if(d===this.bo)return
this.bo=d
this.af()},
amU(d){var x=d.b,w=this.b_,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.E(u,x,d.c,1/0)},
aIq(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b_?null:d
x=t.aa
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b_)/x:0}u=Math.max(0,w-t.ak)
if(u===0)return null
return t.amU(d).r8(Math.max(s,e-u),0)},
b2(d){var x=this.A$
x=x==null?null:x.a_(C.aZ,1/0,x.gb5())
return x==null?0:x},
aT(d){var x=this.A$
x=x==null?null:x.a_(C.aw,1/0,x.gaC())
return x==null?0:x},
aR(d){var x=this.A$
x=x==null?null:x.a_(C.bc,Math.max(d,this.b_),x.gbg())
return x==null?0:x},
aW(d){var x=this.A$
x=x==null?null:x.a_(C.ba,Math.max(d,this.b_),x.gbc())
return x==null?0:x},
aOU(d,e){var x=this.amU(e),w=d.gc2(),v=d.a_(C.aD,x,w),u=this.aIq(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a_(C.aD,u,w))},
ce(d){var x=this.A$
if(x==null)return new A.D(A.aa(0,d.a,d.b),A.aa(0,d.c,d.d))
return d.aF(this.aOU(x,d).b)},
hg(d,e){var x=this.A$
if(x==null)return null
return x.i6(this.aOU(x,d).a,e)},
bB(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.O.prototype.ga5.call(u))
u.fy=new A.D(A.aa(0,x.a,x.b),A.aa(0,x.c,x.d))
return}x=y.a
t.bn(u.amU(x.a(A.O.prototype.ga5.call(u))),!0)
w=u.aIq(x.a(A.O.prototype.ga5.call(u)),t.gL().b)
if(w!=null)t.bn(w,!0)
u.fy=x.a(A.O.prototype.ga5.call(u)).aF(t.gL())
v=u.gL().a-t.gL().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.q(u.bo===C.D&&v<0?v:0,0)},
gaNk(){var x,w=this.A$
if(w!=null)x=w.gL().a>this.gL().a+1e-10||w.gL().b>this.gL().b+1e-10
else x=!1
return x},
M(d,e){var x,w,v,u=this
if(u.gL().gaP(0)||!u.gaNk()){u.bP.sd6(null)
if(!u.gL().gaP(0))u.JV(d,e)
return}x=u.bP
w=u.cx
w===$&&A.p()
v=u.gL()
x.sd6(d.afp(w,e,new A.C(0,0,0+v.a,0+v.b),A.oB.prototype.gmj.call(u),x.a))},
zz(d){var x
if(this.gaNk()){x=this.gL()
x=new A.C(0,0,0+x.a,0+x.b)}else x=null
return x},
m(){this.bP.sd6(null)
this.kE()}}
B.cQL.prototype={
aJ(d){var x=new B.c7l(this.e,this.f,A.dt(d),C.M,A.aS(),null,new A.be(),A.aS())
x.aI()
x.sbr(null)
return x},
aY(d,e){y.n.a(e)
e.szI(this.e)
e.siB(this.f)
e.sbV(A.dt(d))}}
B.c7l.prototype={
szI(d){if(d===this.A)return
this.A=d
this.af()},
siB(d){if(d.i(0,this.aa))return
this.aa=d
this.af()},
sbV(d){if(d==this.ak)return
this.ak=d
this.af()},
gavm(){var x,w=this.cD
w=A.vf(w.a,w.b,0)
x=this.bP
w.pp(x,x,1,1)
return w},
atN(d,e){var x,w,v=d.a,u=e.b,t=v>u?Math.min(1,u/v):1
v=d.b
u=e.d
if(v>u)t=Math.min(t,u/v)
x=d.bp(0,t)
w=e.aF(x)
v=this.aa.Y(this.ak).a0I(x,new A.C(0,0,0+w.a,0+w.b))
return new A.bC(w,t,new A.q(v.a,v.b))},
ce(d){var x,w=this
if(!(w.A&&w.A$!=null))return w.aHq(d)
x=w.A$
return w.atN(x.a_(C.aD,D.cm,x.gc2()),d).a},
hg(d,e){var x,w,v,u=this
if(!(u.A&&u.A$!=null))return u.aii(d,e)
x=u.A$.i6(D.cm,e)
if(x==null)return null
w=u.A$
v=u.atN(w.a_(C.aD,D.cm,w.gc2()),d)
return v.c.b+x*v.b},
bB(){var x,w,v,u,t=this,s=t.A$
if(t.A&&s!=null){s.bn(D.cm,!0)
x=t.atN(s.gL(),y.a.a(A.O.prototype.ga5.call(t)))
t.fy=x.a
t.bP=x.b
t.cD=x.c}else{t.oG()
t.bP=1
t.cD=C.M}w=new B.jTI(t)
v=s==null
t.b_=w.$1(v?null:s.xC(C.aN,!0))
t.bo=w.$1(v?null:s.xC(C.fP,!0))
for(u=t.d;u!=null;u=u.gdE())if(u instanceof E.bjx){u.A=t
break}},
i9(d){var x=this
if(!(x.A&&x.A$!=null))return x.UB(d)
return d===C.aN?x.b_:x.bo},
M(d,e){var x,w,v=this,u=v.A$
if(u==null)return
x=v.A
if(!x||v.bP===1){v.dM.sd6(null)
d.f2(u,e.av(0,v.cD))
return}x=v.dM
w=v.cx
w===$&&A.p()
x.sd6(d.zX(w,e,v.gavm(),new B.jTH(u),x.a))},
cN(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.JU(d,e)
return d.AJ(new B.jTG(x),e,x.gavm())},
iH(d,e){var x=this
if(!(x.A&&x.A$!=null))return x.aHp(d,e)
e.iV(x.gavm())},
m(){this.dM.sd6(null)
this.kE()}}
var z=a.updateTypes(["r(r)"])
B.jTI.prototype={
$1(d){var x
if(d==null)x=null
else{x=this.a
x=x.cD.b+d*x.bP}return x},
$S:478}
B.jTH.prototype={
$2(d,e){return d.f2(this.a,e)},
$S:67}
B.jTG.prototype={
$2(d,e){return this.a.A$.da(d,e)},
$S:22};(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.biY.prototype,"gb5","b2",0)
x(w,"gaC","aT",0)
x(w,"gbg","aR",0)
x(w,"gbc","aW",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(A.ba,[B.KN,B.cQL])
w(B.biY,A.oB)
w(B.c7l,A.k5)
w(B.jTI,A.da)
x(A.dW,[B.jTH,B.jTG])})()
A.ct(b.typeUniverse,JSON.parse('{"KN":{"ba":[],"aT":[],"b":[]},"biY":{"I":[],"bJ":["I"],"O":[],"aZ":[]},"cQL":{"ba":[],"aT":[],"b":[]},"c7l":{"I":[],"bJ":["I"],"O":[],"aZ":[]}}'))
var y={a:A.L("E"),d:A.L("e8"),p:A.L("biY"),n:A.L("c7l")}};
(a=>{a["F1NxphxucOrPVBCRJ+vuXPFxbfU="]=a.current})($__dart_deferred_initializers__);