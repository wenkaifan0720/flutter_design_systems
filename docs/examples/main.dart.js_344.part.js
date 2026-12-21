((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={bRE:function bRE(d,e,f,g,h,i,j){var _=this
_.A=null
_.a8=d
_.al=e
_.b2=f
_.bQ=_.bt=null
_.cF=g
_.A$=h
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
_.dx=$},hhJ:function hhJ(d){this.a=d},
cL(d,e,f){return new B.iQ(f,d,e,null)},
iQ:function iQ(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g}},E,D
A=c[0]
C=c[2]
B=a.updateHolder(c[337],B)
E=c[349]
D=c[369]
B.bRE.prototype={
aU5(d){switch(d.a){case 6:return!0
case 1:case 2:case 0:case 4:case 3:case 5:return!1}},
sxX(d){var x=this,w=x.a8
if(w===d)return
x.a8=d
if(x.aU5(w)||x.aU5(d))x.af()
else{x.bQ=x.bt=null
x.bD()}},
siT(d){var x=this
if(x.al.j(0,d))return
x.al=d
x.A=x.bQ=x.bt=null
x.bD()},
sbW(d){var x=this
if(x.b2==d)return
x.b2=d
x.A=x.bQ=x.bt=null
x.bD()},
c8(d){var x,w=this.A$
if(w!=null){x=w.a0(C.aE,D.cb,w.gc4())
switch(this.a8.a){case 6:return d.aE(new A.B(0,d.b,0,d.d).a17(x))
case 1:case 2:case 0:case 4:case 3:case 5:return d.a17(x)}}else return new A.D(A.ab(0,d.a,d.b),A.ab(0,d.c,d.d))},
fR(d,e){var x=this.A$
return x==null?null:x.hS(D.cb,e)},
by(){var x,w,v=this,u=v.A$
if(u!=null){u.bk(D.cb,!0)
switch(v.a8.a){case 6:u=y.a
x=u.a(A.P.prototype.ga6.call(v))
w=new A.B(0,x.b,0,x.d).a17(v.A$.gM())
v.fy=u.a(A.P.prototype.ga6.call(v)).aE(w)
break
case 1:case 2:case 0:case 4:case 3:case 5:v.fy=y.a.a(A.P.prototype.ga6.call(v)).a17(v.A$.gM())
break}v.bQ=v.bt=null}else{u=y.a.a(A.P.prototype.ga6.call(v))
v.fy=new A.D(A.ab(0,u.a,u.b),A.ab(0,u.c,u.d))}},
ayZ(){var x,w,v,u,t,s,r,q,p,o,n=this
if(n.bQ!=null)return
if(n.A$==null){n.bt=!1
n.bQ=A.kk()}else{x=n.A
if(x==null)x=n.A=n.al.a2(n.b2)
w=n.A$.gM()
v=E.or_(n.a8,w,n.gM())
u=v.b
t=v.a
s=w.a
r=w.b
q=x.Ul(t,new A.z(0,0,0+s,0+r))
p=n.gM()
o=x.Ul(u,new A.z(0,0,0+p.a,0+p.b))
p=q.a
n.bt=q.c-p<s||q.d-q.b<r
r=A.uR(o.a,o.b,0)
r.os(u.a/t.a,u.b/t.b,1,1)
r.je(-p,-q.b,0,1)
n.bQ=r}},
b13(d,e){var x,w,v,u,t=this,s=t.bQ
s.toString
x=A.UD(s)
if(x==null){s=t.cx
s===$&&A.q()
w=t.bQ
w.toString
v=A.rB.prototype.glu.call(t)
u=t.ch.a
return d.zD(s,e,w,v,u instanceof A.Kt?u:null)}else t.lj(d,e.aw(0,x))
return null},
J(d,e){var x,w,v,u,t=this
if(t.A$==null||t.gM().gaU(0)||t.A$.gM().gaU(0))return
t.ayZ()
x=t.bt
x.toString
if(x&&t.cF!==C.D){x=t.cx
x===$&&A.q()
w=t.gM()
v=t.ch
u=v.a
u=u instanceof A.anu?u:null
v.sdh(d.yf(x,e,new A.z(0,0,0+w.a,0+w.b),t.gcaE(),t.cF,u))}else t.ch.sdh(t.b13(d,e))},
cP(d,e){var x,w=this
if(!w.gM().gaU(0)){x=w.A$
x=x==null?null:x.gM().gaU(0)
x=x===!0}else x=!0
if(x)return!1
w.ayZ()
return d.Ab(new B.hhJ(w),e,w.bQ)},
Cw(d){return!this.gM().gaU(0)&&!d.gM().gaU(0)},
iZ(d,e){var x
if(!(!this.gM().gaU(0)&&!d.gM().gaU(0)))e.ak1()
else{this.ayZ()
x=this.bQ
x.toString
e.jb(x)}}}
B.iQ.prototype={
aL(d){var x=new B.bRE(this.e,this.f,A.dw(d),C.D,null,new A.bg(),A.aU())
x.aK()
x.sbr(null)
return x},
aZ(d,e){e.sxX(this.e)
e.siT(this.f)
e.sbW(A.dw(d))
if(C.D!==e.cF){e.cF=C.D
e.bD()
e.dz()}}}
var z=a.updateTypes(["Kt?(Ad,p)"])
B.hhJ.prototype={
$2(d,e){return this.a.Ll(d,e)},
$S:23};(function installTearOffs(){var x=a._instance_2u
x(B.bRE.prototype,"gcaE","b13",0)})();(function inheritance(){var x=a.inherit
x(B.bRE,A.kF)
x(B.hhJ,A.dX)
x(B.iQ,A.be)})()
A.cF(b.typeUniverse,JSON.parse('{"bRE":{"I":[],"bK":["I"],"P":[],"aY":[]},"iQ":{"be":[],"aV":[],"b":[]}}'))
var y={a:A.L("B")}};
(a=>{a["M2yU3J63JEiJ+tihuVG5wD2ffWY="]=a.current})($__dart_deferred_initializers__);