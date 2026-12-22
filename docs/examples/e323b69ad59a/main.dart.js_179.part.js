((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
i0(d,e,f,g,h){return new B.OD(h,g,e,f,d,null)},
OD:function OD(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bxd:function bxd(d,e,f,g,h,i,j,k,l){var _=this
_.A=d
_.a5=e
_.ak=f
_.b4=g
_.bt=h
_.bK=i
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
B=a.updateHolder(c[324],B)
B.OD.prototype={
aL(d){var x,w,v=this,u=null,t=A.dD(d)
if(t==null)t=C.U
x=new A.ay(u,y.r)
x.au(u,y.h)
w=new A.ay(u,y.F)
w.au(u,y.w)
w=new B.bxd(v.e,v.f,v.r,v.w,t,x,u,new A.bc(),w)
w.aK()
w.sbm(u)
return w},
aX(d,e){var x,w=this
y.p.a(e)
e.sd5l(w.e)
e.sd5j(w.f)
e.sd2x(w.r)
e.sQJ(w.w)
x=A.dD(d)
e.sc1(x==null?C.U:x)}}
B.bxd.prototype={
sd5l(d){if(d===this.A)return
this.A=d
this.ae()},
sd5j(d){if(d==this.a5)return
this.a5=d
this.ae()},
sd2x(d){if(d===this.ak)return
this.ak=d
this.ae()},
sQJ(d){if(d===this.b4)return
this.b4=d
this.ae()},
sc1(d){if(d===this.bt)return
this.bt=d
this.ae()},
avg(d){var x=d.b,w=this.b4,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.B(u,x,d.c,1/0)},
aTt(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b4?null:d
x=t.a5
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b4)/x:0}u=Math.max(0,w-t.ak)
if(u===0)return null
return t.avg(d).u4(Math.max(s,e-u),0)},
b6(d){var x=this.A$
x=x==null?null:x.a_(C.aV,1/0,x.gb5())
return x==null?0:x},
b0(d){var x=this.A$
x=x==null?null:x.a_(C.at,1/0,x.gaF())
return x==null?0:x},
aW(d){var x=this.A$
x=x==null?null:x.a_(C.bh,Math.max(d,this.b4),x.gbg())
return x==null?0:x},
b_(d){var x=this.A$
x=x==null?null:x.a_(C.ba,Math.max(d,this.b4),x.gbe())
return x==null?0:x},
b_y(d,e){var x=this.avg(e),w=d.gc3(),v=d.a_(C.aE,x,w),u=this.aTt(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a_(C.aE,u,w))},
ca(d){var x=this.A$
if(x==null)return new A.E(A.ad(0,d.a,d.b),A.ad(0,d.c,d.d))
return d.aJ(this.b_y(x,d).b)},
h2(d,e){var x=this.A$
if(x==null)return null
return x.ia(this.b_y(x,d).a,e)},
bA(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.Q.prototype.ga6.call(u))
u.fy=new A.E(A.ad(0,x.a,x.b),A.ad(0,x.c,x.d))
return}x=y.a
t.bl(u.avg(x.a(A.Q.prototype.ga6.call(u))),!0)
w=u.aTt(x.a(A.Q.prototype.ga6.call(u)),t.gK().b)
if(w!=null)t.bl(w,!0)
u.fy=x.a(A.Q.prototype.ga6.call(u)).aJ(t.gK())
v=u.gK().a-t.gK().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.bt===C.C&&v<0?v:0,0)},
gaYP(){var x,w=this.A$
if(w!=null)x=w.gK().a>this.gK().a+1e-10||w.gK().b>this.gK().b+1e-10
else x=!1
return x},
J(d,e){var x,w,v,u=this
if(u.gK().gb2(0)||!u.gaYP()){u.bK.scz(null)
if(!u.gK().gb2(0))u.Gp(d,e)
return}x=u.bK
w=u.cx
w===$&&A.r()
v=u.gK()
x.scz(d.a7z(w,e,new A.y(0,0,0+v.a,0+v.b),A.po.prototype.gjQ.call(u),x.a))},
Bs(d){var x
if(this.gaYP()){x=this.gK()
x=new A.y(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.bK.scz(null)
this.jC()}}
var z=a.updateTypes(["q(q)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bxd.prototype,"gb5","b6",0)
x(w,"gaF","b0",0)
x(w,"gbg","aW",0)
x(w,"gbe","b_",0)})();(function inheritance(){var x=a.inherit
x(B.OD,A.b1)
x(B.bxd,A.po)})()
A.cA(b.typeUniverse,JSON.parse('{"OD":{"b1":[],"aS":[],"b":[]},"bxd":{"I":[],"bD":["I"],"Q":[],"aX":[]}}'))
var y={a:A.M("B"),d:A.M("ed"),h:A.M("pB"),w:A.M("cL"),r:A.M("ay<pB>"),F:A.M("ay<cL>"),p:A.M("bxd")}};
(a=>{a["TeSf2Hd2vr2+GVj4Jbl38I56wYM="]=a.current})($__dart_deferred_initializers__);