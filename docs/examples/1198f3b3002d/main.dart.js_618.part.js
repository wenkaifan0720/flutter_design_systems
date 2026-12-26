((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
ic(d,e,f,g,h){return new B.Qd(h,g,e,f,d,null)},
Qd:function Qd(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bC4:function bC4(d,e,f,g,h,i,j,k,l){var _=this
_.v=d
_.a3=e
_.ai=f
_.b2=g
_.bt=h
_.by=i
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
B=a.updateHolder(c[342],B)
B.Qd.prototype={
aI(d){var x,w,v=this,u=null,t=A.dK(d)
if(t==null)t=C.U
x=new A.au(u,y.r)
x.an(u,y.h)
w=new A.au(u,y.F)
w.an(u,y.w)
w=new B.bC4(v.e,v.f,v.r,v.w,t,x,u,new A.b0(),w)
w.aH()
w.sbh(u)
return w},
aW(d,e){var x,w=this
y.p.a(e)
e.sdjl(w.e)
e.sdjj(w.f)
e.sdgn(w.r)
e.sT4(w.w)
x=A.dK(d)
e.sc3(x==null?C.U:x)}}
B.bC4.prototype={
sdjl(d){if(d===this.v)return
this.v=d
this.ac()},
sdjj(d){if(d==this.a3)return
this.a3=d
this.ac()},
sdgn(d){if(d===this.ai)return
this.ai=d
this.ac()},
sT4(d){if(d===this.b2)return
this.b2=d
this.ac()},
sc3(d){if(d===this.bt)return
this.bt=d
this.ac()},
aA2(d){var x=d.b,w=this.b2,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.B(u,x,d.c,1/0)},
aZn(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b2?null:d
x=t.a3
if(x==null)w=t.v
else{v=d.b
w=v<1/0?Math.max(v,t.b2)/x:0}u=Math.max(0,w-t.ai)
if(u===0)return null
return t.aA2(d).tt(Math.max(s,e-u),0)},
b5(d){var x=this.v$
x=x==null?null:x.Z(C.aR,1/0,x.gb4())
return x==null?0:x},
b_(d){var x=this.v$
x=x==null?null:x.Z(C.ar,1/0,x.gaD())
return x==null?0:x},
aX(d){var x=this.v$
x=x==null?null:x.Z(C.bf,Math.max(d,this.b2),x.gbf())
return x==null?0:x},
aZ(d){var x=this.v$
x=x==null?null:x.Z(C.b3,Math.max(d,this.b2),x.gbc())
return x==null?0:x},
b5Z(d,e){var x=this.aA2(e),w=d.gbU(),v=d.Z(C.aA,x,w),u=this.aZn(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.Z(C.aA,u,w))},
c2(d){var x=this.v$
if(x==null)return new A.D(A.ae(0,d.a,d.b),A.ae(0,d.c,d.d))
return d.aK(this.b5Z(x,d).b)},
fN(d,e){var x=this.v$
if(x==null)return null
return x.hH(this.b5Z(x,d).a,e)},
br(){var x,w,v,u=this,t=u.v$
if(t==null){x=y.a.a(A.P.prototype.ga5.call(u))
u.fy=new A.D(A.ae(0,x.a,x.b),A.ae(0,x.c,x.d))
return}x=y.a
t.bl(u.aA2(x.a(A.P.prototype.ga5.call(u))),!0)
w=u.aZn(x.a(A.P.prototype.ga5.call(u)),t.gH().b)
if(w!=null)t.bl(w,!0)
u.fy=x.a(A.P.prototype.ga5.call(u)).aK(t.gH())
v=u.gH().a-t.gH().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.q(u.bt===C.B&&v<0?v:0,0)},
gb47(){var x,w=this.v$
if(w!=null)x=w.gH().a>this.gH().a+1e-10||w.gH().b>this.gH().b+1e-10
else x=!1
return x},
K(d,e){var x,w,v,u=this
if(u.gH().gb3(0)||!u.gb47()){u.by.sce(null)
if(!u.gH().gb3(0))u.HQ(d,e)
return}x=u.by
w=u.cx
w===$&&A.r()
v=u.gH()
x.sce(d.Th(w,e,new A.w(0,0,0+v.a,0+v.b),A.pf.prototype.gjy.call(u),x.a))},
A6(d){var x
if(this.gb47()){x=this.gH()
x=new A.w(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.by.sce(null)
this.jt()}}
var z=a.updateTypes(["p(p)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bC4.prototype,"gb4","b5",0)
x(w,"gaD","b_",0)
x(w,"gbf","aX",0)
x(w,"gbc","aZ",0)})();(function inheritance(){var x=a.inherit
x(B.Qd,A.aZ)
x(B.bC4,A.pf)})()
A.cs(b.typeUniverse,JSON.parse('{"Qd":{"aZ":[],"aQ":[],"b":[]},"bC4":{"H":[],"bw":["H"],"P":[],"aR":[]}}'))
var y={a:A.M("B"),d:A.M("e1"),h:A.M("oK"),w:A.M("cz"),r:A.M("au<oK>"),F:A.M("au<cz>"),p:A.M("bC4")}};
(a=>{a["dAYrMe16Uig+XCecLo4UCjMNc5Y="]=a.current})($__dart_deferred_initializers__);