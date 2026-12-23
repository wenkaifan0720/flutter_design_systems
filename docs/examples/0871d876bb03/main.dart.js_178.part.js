((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
i3(d,e,f,g,h){return new B.P0(h,g,e,f,d,null)},
P0:function P0(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
byr:function byr(d,e,f,g,h,i,j,k,l){var _=this
_.A=d
_.a5=e
_.ak=f
_.b4=g
_.bt=h
_.bI=i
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
_.dx=$}}
A=c[0]
C=c[2]
B=a.updateHolder(c[328],B)
B.P0.prototype={
aJ(d){var x,w,v=this,u=null,t=A.dD(d)
if(t==null)t=C.U
x=new A.ax(u,y.r)
x.aq(u,y.h)
w=new A.ax(u,y.F)
w.aq(u,y.w)
w=new B.byr(v.e,v.f,v.r,v.w,t,x,u,new A.b4(),w)
w.aH()
w.sbi(u)
return w},
aY(d,e){var x,w=this
y.p.a(e)
e.sd7y(w.e)
e.sd7w(w.f)
e.sd4G(w.r)
e.sR_(w.w)
x=A.dD(d)
e.sc1(x==null?C.U:x)}}
B.byr.prototype={
sd7y(d){if(d===this.A)return
this.A=d
this.ae()},
sd7w(d){if(d==this.a5)return
this.a5=d
this.ae()},
sd4G(d){if(d===this.ak)return
this.ak=d
this.ae()},
sR_(d){if(d===this.b4)return
this.b4=d
this.ae()},
sc1(d){if(d===this.bt)return
this.bt=d
this.ae()},
avT(d){var x=d.b,w=this.b4,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.B(u,x,d.c,1/0)},
aUp(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b4?null:d
x=t.a5
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b4)/x:0}u=Math.max(0,w-t.ak)
if(u===0)return null
return t.avT(d).ud(Math.max(s,e-u),0)},
b5(d){var x=this.A$
x=x==null?null:x.Z(C.aU,1/0,x.gb6())
return x==null?0:x},
b0(d){var x=this.A$
x=x==null?null:x.Z(C.at,1/0,x.gaF())
return x==null?0:x},
aW(d){var x=this.A$
x=x==null?null:x.Z(C.bi,Math.max(d,this.b4),x.gbf())
return x==null?0:x},
b_(d){var x=this.A$
x=x==null?null:x.Z(C.ba,Math.max(d,this.b4),x.gbd())
return x==null?0:x},
b0w(d,e){var x=this.avT(e),w=d.gc3(),v=d.Z(C.aE,x,w),u=this.aUp(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.Z(C.aE,u,w))},
c8(d){var x=this.A$
if(x==null)return new A.E(A.ad(0,d.a,d.b),A.ad(0,d.c,d.d))
return d.aK(this.b0w(x,d).b)},
fZ(d,e){var x=this.A$
if(x==null)return null
return x.i7(this.b0w(x,d).a,e)},
bw(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.Q.prototype.ga6.call(u))
u.fy=new A.E(A.ad(0,x.a,x.b),A.ad(0,x.c,x.d))
return}x=y.a
t.bn(u.avT(x.a(A.Q.prototype.ga6.call(u))),!0)
w=u.aUp(x.a(A.Q.prototype.ga6.call(u)),t.gJ().b)
if(w!=null)t.bn(w,!0)
u.fy=x.a(A.Q.prototype.ga6.call(u)).aK(t.gJ())
v=u.gJ().a-t.gJ().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.bt===C.B&&v<0?v:0,0)},
gaZM(){var x,w=this.A$
if(w!=null)x=w.gJ().a>this.gJ().a+1e-10||w.gJ().b>this.gJ().b+1e-10
else x=!1
return x},
K(d,e){var x,w,v,u=this
if(u.gJ().gb2(0)||!u.gaZM()){u.bI.scu(null)
if(!u.gJ().gb2(0))u.GA(d,e)
return}x=u.bI
w=u.cx
w===$&&A.r()
v=u.gJ()
x.scu(d.a80(w,e,new A.x(0,0,0+v.a,0+v.b),A.pd.prototype.gjL.call(u),x.a))},
BK(d){var x
if(this.gaZM()){x=this.gJ()
x=new A.x(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.bI.scu(null)
this.jy()}}
var z=a.updateTypes(["q(q)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.byr.prototype,"gb6","b5",0)
x(w,"gaF","b0",0)
x(w,"gbf","aW",0)
x(w,"gbd","b_",0)})();(function inheritance(){var x=a.inherit
x(B.P0,A.b1)
x(B.byr,A.pd)})()
A.cw(b.typeUniverse,JSON.parse('{"P0":{"b1":[],"aR":[],"b":[]},"byr":{"I":[],"bB":["I"],"Q":[],"aU":[]}}'))
var y={a:A.M("B"),d:A.M("ed"),h:A.M("pG"),w:A.M("cI"),r:A.M("ax<pG>"),F:A.M("ax<cI>"),p:A.M("byr")}};
(a=>{a["gG6X5zRFCXs9OHma/SFL64ylZtc="]=a.current})($__dart_deferred_initializers__);