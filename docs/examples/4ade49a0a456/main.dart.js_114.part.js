((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
wRd(d,e){return new B.jv(d,e.m("jv<0>"))},
jv:function jv(d,e){this.a=d
this.$ti=e},
d1v:function d1v(d,e,f,g,h,i,j){var _=this
_.u=null
_.a5=d
_.ai=e
_.b3=f
_.bT=_.bH=null
_.cE=g
_.u$=h
_.dy=i
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=j
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
kKn:function kKn(d){this.a=d},
cv(d,e,f){return new B.kj(f,d,e,null)},
rS(d){return new A.u(1/0,1/0,d,null)},
kj:function kj(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
cQ0(){var x=0,w=A.b6(y.f)
var $async$cQ0=A.b7(function(d,e){if(d===1)return A.b3(e,w)
for(;;)switch(x){case 0:x=2
return A.aR(C.pA.qe("HapticFeedback.vibrate","HapticFeedbackType.lightImpact",y.f),$async$cQ0)
case 2:return A.b4(null,w)}})
return A.b5($async$cQ0,w)}},E,F,D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[456],B)
E=c[856]
F=c[462]
D=c[475]
B.jv.prototype={
v5(d,e){return new B.jv(J.bOn(this.a,e),e.m("jv<0>"))},
gah(d){return J.fD(this.a)},
t(d,e){return J.J1(this.a,e)}}
B.d1v.prototype={
bsD(d){switch(d.a){case 6:return!0
case 1:case 2:case 0:case 4:case 3:case 5:return!1}},
sEG(d){var x=this,w=x.a5
if(w===d)return
x.a5=d
if(x.bsD(w)||x.bsD(d))x.aq()
else{x.bT=x.bH=null
x.bn()}},
skd(d){var x=this
if(x.ai.i(0,d))return
x.ai=d
x.u=x.bT=x.bH=null
x.bn()},
scX(d){var x=this
if(x.b3==d)return
x.b3=d
x.u=x.bT=x.bH=null
x.bn()},
c6(d){var x,w=this.u$
if(w!=null){x=w.a3(C.aG,D.cs,w.gbZ())
switch(this.a5.a){case 6:return d.aS(new A.C(0,d.b,0,d.d).a4v(x))
case 1:case 2:case 0:case 4:case 3:case 5:return d.a4v(x)}}else return new A.F(A.al(0,d.a,d.b),A.al(0,d.c,d.d))},
hT(d,e){var x=this.u$
return x==null?null:x.iJ(D.cs,e)},
bB(){var x,w,v=this,u=v.u$
if(u!=null){u.by(D.cs,!0)
switch(v.a5.a){case 6:u=y.a
x=u.a(A.X.prototype.ga8.call(v))
w=new A.C(0,x.b,0,x.d).a4v(v.u$.gI())
v.fy=u.a(A.X.prototype.ga8.call(v)).aS(w)
break
case 1:case 2:case 0:case 4:case 3:case 5:v.fy=y.a.a(A.X.prototype.ga8.call(v)).a4v(v.u$.gI())
break}v.bT=v.bH=null}else{u=y.a.a(A.X.prototype.ga8.call(v))
v.fy=new A.F(A.al(0,u.a,u.b),A.al(0,u.c,u.d))}},
b_T(){var x,w,v,u,t,s,r,q,p,o,n=this
if(n.bT!=null)return
if(n.u$==null){n.bH=!1
n.bT=A.k2()}else{x=n.u
if(x==null)x=n.u=n.ai.a7(n.b3)
w=n.u$.gI()
v=F.vdp(n.a5,w,n.gI())
u=v.b
t=v.a
s=w.a
r=w.b
q=x.TW(t,new A.y(0,0,0+s,0+r))
p=n.gI()
o=x.TW(u,new A.y(0,0,0+p.a,0+p.b))
p=q.a
n.bH=q.c-p<s||q.d-q.b<r
r=A.lW(o.a,o.b,0)
r.kR(u.a/t.a,u.b/t.b,1,1)
r.hZ(-p,-q.b,0,1)
n.bT=r}},
bEK(d,e){var x,w,v,u,t=this,s=t.bT
s.toString
x=A.Wg(s)
if(x==null){s=t.cx
s===$&&A.q()
w=t.bT
w.toString
v=A.ha.prototype.ghQ.call(t)
u=t.ch.a
return d.nU(s,e,w,v,u instanceof A.p5?u:null)}else t.fn(d,e.aE(0,x))
return null},
J(d,e){var x,w,v,u,t=this
if(t.u$==null||t.gI().gb8(0)||t.u$.gI().gb8(0))return
t.b_T()
x=t.bH
x.toString
if(x&&t.cE!==C.t){x=t.cx
x===$&&A.q()
w=t.gI()
v=t.ch
u=v.a
u=u instanceof A.ma?u:null
v.sbE(d.Aq(x,e,new A.y(0,0,0+w.a,0+w.b),t.gdiT(),t.cE,u))}else t.ch.sbE(t.bEK(d,e))},
cD(d,e){var x,w=this
if(!w.gI().gb8(0)){x=w.u$
x=x==null?null:x.gI().gb8(0)
x=x===!0}else x=!0
if(x)return!1
w.b_T()
return d.nK(new B.kKn(w),e,w.bT)},
vh(d){return!this.gI().gb8(0)&&!d.gI().gb8(0)},
f6(d,e){var x
if(!(!this.gI().gb8(0)&&!d.gI().gb8(0)))e.aGr()
else{this.b_T()
x=this.bT
x.toString
e.h6(x)}}}
B.kj.prototype={
aI(d){var x=null,w=A.ev(d),v=new A.as(x,y.p)
v.ap(x,y.d)
v=new B.d1v(this.e,this.f,w,C.t,x,new A.b2(),v)
v.aH()
v.sbl(x)
return v},
b_(d,e){e.sEG(this.e)
e.skd(this.f)
e.scX(A.ev(d))
if(C.t!==e.cE){e.cE=C.t
e.bn()
e.e2()}}}
var z=a.updateTypes(["p5?(uk,p)","cw<~>()"])
B.kKn.prototype={
$2(d,e){return this.a.vJ(d,e)},
$S:18};(function installTearOffs(){var x=a._instance_2u,w=a._static_0
x(B.d1v.prototype,"gdiT","bEK",0)
w(B,"xo9","cQ0",1)})();(function inheritance(){var x=a.inherit
x(B.jv,A.bCz)
x(B.d1v,A.bW)
x(B.kKn,A.ep)
x(B.kj,A.b_)})()
A.cL(b.typeUniverse,JSON.parse('{"jv":{"ee":["1"],"a0":["1"],"iZ":["1"],"bx":["1"],"ee.E":"1","bx.E":"1"},"d1v":{"bW":[],"G":[],"bE":["G"],"X":[],"aP":[]},"kj":{"b_":[],"aO":[],"b":[]}}'))
var y={a:A.O("C"),d:A.O("cx"),p:A.O("as<cx>"),f:A.O("~")};(function constants(){E.A9=new A.f(1,0.17254901960784313,0.17254901960784313,0.1803921568627451,C.f)
E.cu=new A.Oa(0.001,0.1)})()};
(a=>{a["9lcY+jXqN/Q1wW530Q3WrCXx9As="]=a.current})($__dart_deferred_initializers__);