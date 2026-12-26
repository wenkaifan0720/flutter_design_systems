((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
i7(d,e,f,g,h){return new B.Pz(h,g,e,f,d,null)},
Pz:function Pz(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bA_:function bA_(d,e,f,g,h,i,j,k,l){var _=this
_.v=d
_.a4=e
_.aj=f
_.b4=g
_.br=h
_.bD=i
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
B=a.updateHolder(c[339],B)
B.Pz.prototype={
aH(d){var x,w,v=this,u=null,t=A.dI(d)
if(t==null)t=C.U
x=new A.aw(u,y.r)
x.an(u,y.h)
w=new A.aw(u,y.F)
w.an(u,y.w)
w=new B.bA_(v.e,v.f,v.r,v.w,t,x,u,new A.b0(),w)
w.aG()
w.sbg(u)
return w},
aW(d,e){var x,w=this
y.p.a(e)
e.sdfJ(w.e)
e.sdfH(w.f)
e.sdcN(w.r)
e.sSa(w.w)
x=A.dI(d)
e.sc4(x==null?C.U:x)}}
B.bA_.prototype={
sdfJ(d){if(d===this.v)return
this.v=d
this.ac()},
sdfH(d){if(d==this.a4)return
this.a4=d
this.ac()},
sdcN(d){if(d===this.aj)return
this.aj=d
this.ac()},
sSa(d){if(d===this.b4)return
this.b4=d
this.ac()},
sc4(d){if(d===this.br)return
this.br=d
this.ac()},
ayz(d){var x=d.b,w=this.b4,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.C(u,x,d.c,1/0)},
aXM(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b4?null:d
x=t.a4
if(x==null)w=t.v
else{v=d.b
w=v<1/0?Math.max(v,t.b4)/x:0}u=Math.max(0,w-t.aj)
if(u===0)return null
return t.ayz(d).tQ(Math.max(s,e-u),0)},
b5(d){var x=this.v$
x=x==null?null:x.Z(C.aR,1/0,x.gb3())
return x==null?0:x},
b_(d){var x=this.v$
x=x==null?null:x.Z(C.as,1/0,x.gaD())
return x==null?0:x},
aX(d){var x=this.v$
x=x==null?null:x.Z(C.be,Math.max(d,this.b4),x.gbe())
return x==null?0:x},
aZ(d){var x=this.v$
x=x==null?null:x.Z(C.b3,Math.max(d,this.b4),x.gbc())
return x==null?0:x},
b4k(d,e){var x=this.ayz(e),w=d.gbY(),v=d.Z(C.aA,x,w),u=this.aXM(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.Z(C.aA,u,w))},
c2(d){var x=this.v$
if(x==null)return new A.D(A.ad(0,d.a,d.b),A.ad(0,d.c,d.d))
return d.aJ(this.b4k(x,d).b)},
fO(d,e){var x=this.v$
if(x==null)return null
return x.hP(this.b4k(x,d).a,e)},
bs(){var x,w,v,u=this,t=u.v$
if(t==null){x=y.a.a(A.P.prototype.ga5.call(u))
u.fy=new A.D(A.ad(0,x.a,x.b),A.ad(0,x.c,x.d))
return}x=y.a
t.bl(u.ayz(x.a(A.P.prototype.ga5.call(u))),!0)
w=u.aXM(x.a(A.P.prototype.ga5.call(u)),t.gH().b)
if(w!=null)t.bl(w,!0)
u.fy=x.a(A.P.prototype.ga5.call(u)).aJ(t.gH())
v=u.gH().a-t.gH().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.q(u.br===C.C&&v<0?v:0,0)},
gb2u(){var x,w=this.v$
if(w!=null)x=w.gH().a>this.gH().a+1e-10||w.gH().b>this.gH().b+1e-10
else x=!1
return x},
K(d,e){var x,w,v,u=this
if(u.gH().gb2(0)||!u.gb2u()){u.bD.scc(null)
if(!u.gH().gb2(0))u.Hh(d,e)
return}x=u.bD
w=u.cx
w===$&&A.r()
v=u.gH()
x.scc(d.Zr(w,e,new A.w(0,0,0+v.a,0+v.b),A.p1.prototype.gjw.call(u),x.a))},
Bk(d){var x
if(this.gb2u()){x=this.gH()
x=new A.w(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.bD.scc(null)
this.jt()}}
var z=a.updateTypes(["p(p)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bA_.prototype,"gb3","b5",0)
x(w,"gaD","b_",0)
x(w,"gbe","aX",0)
x(w,"gbc","aZ",0)})();(function inheritance(){var x=a.inherit
x(B.Pz,A.b_)
x(B.bA_,A.p1)})()
A.cv(b.typeUniverse,JSON.parse('{"Pz":{"b_":[],"aQ":[],"b":[]},"bA_":{"H":[],"bw":["H"],"P":[],"aR":[]}}'))
var y={a:A.M("C"),d:A.M("e4"),h:A.M("pb"),w:A.M("cD"),r:A.M("aw<pb>"),F:A.M("aw<cD>"),p:A.M("bA_")}};
(a=>{a["drZqzri+/wxuK+U/C8HSkjxtkMk="]=a.current})($__dart_deferred_initializers__);