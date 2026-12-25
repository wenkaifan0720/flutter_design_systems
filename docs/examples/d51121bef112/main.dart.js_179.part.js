((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
i8(d,e,f,g,h){return new B.Pr(h,g,e,f,d,null)},
Pr:function Pr(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bzA:function bzA(d,e,f,g,h,i,j,k,l){var _=this
_.v=d
_.a4=e
_.aj=f
_.b3=g
_.bu=h
_.bF=i
_.v$=j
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
B=a.updateHolder(c[335],B)
B.Pr.prototype={
aI(d){var x,w,v=this,u=null,t=A.dG(d)
if(t==null)t=C.U
x=new A.aw(u,y.r)
x.an(u,y.h)
w=new A.aw(u,y.F)
w.an(u,y.w)
w=new B.bzA(v.e,v.f,v.r,v.w,t,x,u,new A.b0(),w)
w.aH()
w.sbi(u)
return w},
aW(d,e){var x,w=this
y.p.a(e)
e.sdf1(w.e)
e.sdf_(w.f)
e.sdc5(w.r)
e.sS4(w.w)
x=A.dG(d)
e.sc3(x==null?C.U:x)}}
B.bzA.prototype={
sdf1(d){if(d===this.v)return
this.v=d
this.ae()},
sdf_(d){if(d==this.a4)return
this.a4=d
this.ae()},
sdc5(d){if(d===this.aj)return
this.aj=d
this.ae()},
sS4(d){if(d===this.b3)return
this.b3=d
this.ae()},
sc3(d){if(d===this.bu)return
this.bu=d
this.ae()},
ayl(d){var x=d.b,w=this.b3,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.C(u,x,d.c,1/0)},
aXt(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b3?null:d
x=t.a4
if(x==null)w=t.v
else{v=d.b
w=v<1/0?Math.max(v,t.b3)/x:0}u=Math.max(0,w-t.aj)
if(u===0)return null
return t.ayl(d).tO(Math.max(s,e-u),0)},
b4(d){var x=this.v$
x=x==null?null:x.Z(C.aS,1/0,x.gb6())
return x==null?0:x},
b0(d){var x=this.v$
x=x==null?null:x.Z(C.as,1/0,x.gaE())
return x==null?0:x},
aX(d){var x=this.v$
x=x==null?null:x.Z(C.bf,Math.max(d,this.b3),x.gbf())
return x==null?0:x},
b_(d){var x=this.v$
x=x==null?null:x.Z(C.b5,Math.max(d,this.b3),x.gbd())
return x==null?0:x},
b3Z(d,e){var x=this.ayl(e),w=d.gc_(),v=d.Z(C.aB,x,w),u=this.aXt(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.Z(C.aB,u,w))},
c4(d){var x=this.v$
if(x==null)return new A.D(A.ad(0,d.a,d.b),A.ad(0,d.c,d.d))
return d.aJ(this.b3Z(x,d).b)},
fX(d,e){var x=this.v$
if(x==null)return null
return x.i1(this.b3Z(x,d).a,e)},
bv(){var x,w,v,u=this,t=u.v$
if(t==null){x=y.a.a(A.P.prototype.ga6.call(u))
u.fy=new A.D(A.ad(0,x.a,x.b),A.ad(0,x.c,x.d))
return}x=y.a
t.bm(u.ayl(x.a(A.P.prototype.ga6.call(u))),!0)
w=u.aXt(x.a(A.P.prototype.ga6.call(u)),t.gH().b)
if(w!=null)t.bm(w,!0)
u.fy=x.a(A.P.prototype.ga6.call(u)).aJ(t.gH())
v=u.gH().a-t.gH().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.q(u.bu===C.C&&v<0?v:0,0)},
gb2a(){var x,w=this.v$
if(w!=null)x=w.gH().a>this.gH().a+1e-10||w.gH().b>this.gH().b+1e-10
else x=!1
return x},
K(d,e){var x,w,v,u=this
if(u.gH().gb2(0)||!u.gb2a()){u.bF.scd(null)
if(!u.gH().gb2(0))u.Hd(d,e)
return}x=u.bF
w=u.cx
w===$&&A.r()
v=u.gH()
x.scd(d.Zg(w,e,new A.w(0,0,0+v.a,0+v.b),A.p1.prototype.gjv.call(u),x.a))},
Bc(d){var x
if(this.gb2a()){x=this.gH()
x=new A.w(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.bF.scd(null)
this.js()}}
var z=a.updateTypes(["p(p)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bzA.prototype,"gb6","b4",0)
x(w,"gaE","b0",0)
x(w,"gbf","aX",0)
x(w,"gbd","b_",0)})();(function inheritance(){var x=a.inherit
x(B.Pr,A.b_)
x(B.bzA,A.p1)})()
A.cv(b.typeUniverse,JSON.parse('{"Pr":{"b_":[],"aQ":[],"b":[]},"bzA":{"H":[],"by":["H"],"P":[],"aR":[]}}'))
var y={a:A.M("C"),d:A.M("e5"),h:A.M("pM"),w:A.M("cG"),r:A.M("aw<pM>"),F:A.M("aw<cG>"),p:A.M("bzA")}};
(a=>{a["HJDeGQ2vPbklSA9g3IoU4jFrJWY="]=a.current})($__dart_deferred_initializers__);