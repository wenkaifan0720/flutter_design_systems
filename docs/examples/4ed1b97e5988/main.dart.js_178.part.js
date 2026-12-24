((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
i4(d,e,f,g,h){return new B.Pa(h,g,e,f,d,null)},
Pa:function Pa(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
byE:function byE(d,e,f,g,h,i,j,k,l){var _=this
_.v=d
_.a4=e
_.aj=f
_.b5=g
_.bt=h
_.bI=i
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
B=a.updateHolder(c[330],B)
B.Pa.prototype={
aI(d){var x,w,v=this,u=null,t=A.dD(d)
if(t==null)t=C.U
x=new A.aw(u,y.r)
x.ao(u,y.h)
w=new A.aw(u,y.F)
w.ao(u,y.w)
w=new B.byE(v.e,v.f,v.r,v.w,t,x,u,new A.b3(),w)
w.aH()
w.sbi(u)
return w},
aZ(d,e){var x,w=this
y.p.a(e)
e.sd8Y(w.e)
e.sd8W(w.f)
e.sd64(w.r)
e.sRb(w.w)
x=A.dD(d)
e.sc2(x==null?C.U:x)}}
B.byE.prototype={
sd8Y(d){if(d===this.v)return
this.v=d
this.ae()},
sd8W(d){if(d==this.a4)return
this.a4=d
this.ae()},
sd64(d){if(d===this.aj)return
this.aj=d
this.ae()},
sRb(d){if(d===this.b5)return
this.b5=d
this.ae()},
sc2(d){if(d===this.bt)return
this.bt=d
this.ae()},
awo(d){var x=d.b,w=this.b5,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.B(u,x,d.c,1/0)},
aUZ(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b5?null:d
x=t.a4
if(x==null)w=t.v
else{v=d.b
w=v<1/0?Math.max(v,t.b5)/x:0}u=Math.max(0,w-t.aj)
if(u===0)return null
return t.awo(d).uf(Math.max(s,e-u),0)},
b4(d){var x=this.v$
x=x==null?null:x.Z(C.aU,1/0,x.gb6())
return x==null?0:x},
b1(d){var x=this.v$
x=x==null?null:x.Z(C.at,1/0,x.gaF())
return x==null?0:x},
aV(d){var x=this.v$
x=x==null?null:x.Z(C.bf,Math.max(d,this.b5),x.gbf())
return x==null?0:x},
b0(d){var x=this.v$
x=x==null?null:x.Z(C.b8,Math.max(d,this.b5),x.gbd())
return x==null?0:x},
b19(d,e){var x=this.awo(e),w=d.gc3(),v=d.Z(C.aE,x,w),u=this.aUZ(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.Z(C.aE,u,w))},
c6(d){var x=this.v$
if(x==null)return new A.D(A.ac(0,d.a,d.b),A.ac(0,d.c,d.d))
return d.aK(this.b19(x,d).b)},
fU(d,e){var x=this.v$
if(x==null)return null
return x.hZ(this.b19(x,d).a,e)},
bx(){var x,w,v,u=this,t=u.v$
if(t==null){x=y.a.a(A.P.prototype.ga6.call(u))
u.fy=new A.D(A.ac(0,x.a,x.b),A.ac(0,x.c,x.d))
return}x=y.a
t.bm(u.awo(x.a(A.P.prototype.ga6.call(u))),!0)
w=u.aUZ(x.a(A.P.prototype.ga6.call(u)),t.gI().b)
if(w!=null)t.bm(w,!0)
u.fy=x.a(A.P.prototype.ga6.call(u)).aK(t.gI())
v=u.gI().a-t.gI().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.q(u.bt===C.B&&v<0?v:0,0)},
gb_p(){var x,w=this.v$
if(w!=null)x=w.gI().a>this.gI().a+1e-10||w.gI().b>this.gI().b+1e-10
else x=!1
return x},
K(d,e){var x,w,v,u=this
if(u.gI().gb2(0)||!u.gb_p()){u.bI.scs(null)
if(!u.gI().gb2(0))u.GA(d,e)
return}x=u.bI
w=u.cx
w===$&&A.r()
v=u.gI()
x.scs(d.a8j(w,e,new A.x(0,0,0+v.a,0+v.b),A.pd.prototype.gjD.call(u),x.a))},
BN(d){var x
if(this.gb_p()){x=this.gI()
x=new A.x(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.bI.scs(null)
this.jx()}}
var z=a.updateTypes(["p(p)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.byE.prototype,"gb6","b4",0)
x(w,"gaF","b1",0)
x(w,"gbf","aV",0)
x(w,"gbd","b0",0)})();(function inheritance(){var x=a.inherit
x(B.Pa,A.b1)
x(B.byE,A.pd)})()
A.cv(b.typeUniverse,JSON.parse('{"Pa":{"b1":[],"aR":[],"b":[]},"byE":{"H":[],"bB":["H"],"P":[],"aU":[]}}'))
var y={a:A.M("B"),d:A.M("eb"),h:A.M("pH"),w:A.M("cG"),r:A.M("aw<pH>"),F:A.M("aw<cG>"),p:A.M("byE")}};
(a=>{a["IOFroeCXdPvE6dyoFH3Sc7bz4lI="]=a.current})($__dart_deferred_initializers__);