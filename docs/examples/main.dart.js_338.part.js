((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,E,B={bOs:function bOs(d,e,f,g,h,i,j){var _=this
_.A=null
_.a8=d
_.al=e
_.b0=f
_.bN=_.br=null
_.cB=g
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
_.dx=$},hbD:function hbD(d){this.a=d},
cK(d,e,f){return new B.iG(f,d,e,null)},
iG:function iG(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g}},D
A=c[0]
C=c[2]
E=c[356]
B=a.updateHolder(c[352],B)
D=c[381]
B.bOs.prototype={
aS4(d){switch(d.a){case 6:return!0
case 1:case 2:case 0:case 4:case 3:case 5:return!1}},
szT(d){var x=this,w=x.a8
if(w===d)return
x.a8=d
if(x.aS4(w)||x.aS4(d))x.ag()
else{x.bN=x.br=null
x.bJ()}},
siL(d){var x=this
if(x.al.i(0,d))return
x.al=d
x.A=x.bN=x.br=null
x.bJ()},
sbU(d){var x=this
if(x.b0==d)return
x.b0=d
x.A=x.bN=x.br=null
x.bJ()},
cf(d){var x,w=this.A$
if(w!=null){x=w.a3(C.aE,D.cq,w.gc6())
switch(this.a8.a){case 6:return d.aG(new A.D(0,d.b,0,d.d).acW(x))
case 1:case 2:case 0:case 4:case 3:case 5:return d.acW(x)}}else return new A.E(A.aa(0,d.a,d.b),A.aa(0,d.c,d.d))},
hn(d,e){var x=this.A$
return x==null?null:x.ii(D.cq,e)},
bB(){var x,w,v=this,u=v.A$
if(u!=null){u.bo(D.cq,!0)
switch(v.a8.a){case 6:u=y.a
x=u.a(A.O.prototype.ga6.call(v))
w=new A.D(0,x.b,0,x.d).acW(v.A$.gL())
v.fy=u.a(A.O.prototype.ga6.call(v)).aG(w)
break
case 1:case 2:case 0:case 4:case 3:case 5:v.fy=y.a.a(A.O.prototype.ga6.call(v)).acW(v.A$.gL())
break}v.bN=v.br=null}else{u=y.a.a(A.O.prototype.ga6.call(v))
v.fy=new A.E(A.aa(0,u.a,u.b),A.aa(0,u.c,u.d))}},
ax3(){var x,w,v,u,t,s,r,q,p,o,n=this
if(n.bN!=null)return
if(n.A$==null){n.br=!1
n.bN=A.k7()}else{x=n.A
if(x==null)x=n.A=n.al.a_(n.b0)
w=n.A$.gL()
v=E.oSm(n.a8,w,n.gL())
u=v.b
t=v.a
s=w.a
r=w.b
q=x.a1D(t,new A.y(0,0,0+s,0+r))
p=n.gL()
o=x.a1D(u,new A.y(0,0,0+p.a,0+p.b))
p=q.a
n.br=q.c-p<s||q.d-q.b<r
r=A.up(o.a,o.b,0)
r.o5(u.a/t.a,u.b/t.b,1,1)
r.j4(-p,-q.b,0,1)
n.bN=r}},
aZU(d,e){var x,w,v,u,t=this,s=t.bN
s.toString
x=A.SZ(s)
if(x==null){s=t.cx
s===$&&A.q()
w=t.bN
w.toString
v=A.rd.prototype.glb.call(t)
u=t.ch.a
return d.yS(s,e,w,v,u instanceof A.JE?u:null)}else t.kZ(d,e.au(0,x))
return null},
J(d,e){var x,w,v,u,t=this
if(t.A$==null||t.gL().gaR(0)||t.A$.gL().gaR(0))return
t.ax3()
x=t.br
x.toString
if(x&&t.cB!==C.C){x=t.cx
x===$&&A.q()
w=t.gL()
v=t.ch
u=v.a
u=u instanceof A.al9?u:null
v.sd7(d.xw(x,e,new A.y(0,0,0+w.a,0+w.b),t.gc70(),t.cB,u))}else t.ch.sd7(t.aZU(d,e))},
cM(d,e){var x,w=this
if(!w.gL().gaR(0)){x=w.A$
x=x==null?null:x.gL().gaR(0)
x=x===!0}else x=!0
if(x)return!1
w.ax3()
return d.zo(new B.hbD(w),e,w.bN)},
BK(d){return!this.gL().gaR(0)&&!d.gL().gaR(0)},
iM(d,e){var x
if(!(!this.gL().gaR(0)&&!d.gL().gaR(0)))e.aip()
else{this.ax3()
x=this.bN
x.toString
e.j0(x)}}}
B.iG.prototype={
aK(d){var x=new B.bOs(this.e,this.f,A.dx(d),C.C,null,new A.be(),A.aT())
x.aI()
x.sbp(null)
return x},
b_(d,e){e.szT(this.e)
e.siL(this.f)
e.sbU(A.dx(d))
if(C.C!==e.cB){e.cB=C.C
e.bJ()
e.dq()}}}
var z=a.updateTypes(["JE?(zJ,p)"])
B.hbD.prototype={
$2(d,e){return this.a.Kk(d,e)},
$S:24};(function installTearOffs(){var x=a._instance_2u
x(B.bOs.prototype,"gc70","aZU",0)})();(function inheritance(){var x=a.inherit
x(B.bOs,A.jU)
x(B.hbD,A.dV)
x(B.iG,A.ba)})()
A.cz(b.typeUniverse,JSON.parse('{"bOs":{"I":[],"bI":["I"],"O":[],"aY":[]},"iG":{"ba":[],"aU":[],"b":[]}}'))
var y={a:A.L("D")}};
(a=>{a["o4PCSxWRL7htrGJmvL7Tyj1UFEo="]=a.current})($__dart_deferred_initializers__);