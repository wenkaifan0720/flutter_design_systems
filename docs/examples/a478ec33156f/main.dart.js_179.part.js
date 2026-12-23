((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
i1(d,e,f,g,h){return new B.OI(h,g,e,f,d,null)},
OI:function OI(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bxG:function bxG(d,e,f,g,h,i,j,k,l){var _=this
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
B=a.updateHolder(c[328],B)
B.OI.prototype={
aL(d){var x,w,v=this,u=null,t=A.dD(d)
if(t==null)t=C.U
x=new A.ay(u,y.r)
x.ar(u,y.h)
w=new A.ay(u,y.F)
w.ar(u,y.w)
w=new B.bxG(v.e,v.f,v.r,v.w,t,x,u,new A.b6(),w)
w.aK()
w.sbk(u)
return w},
aY(d,e){var x,w=this
y.p.a(e)
e.sd5u(w.e)
e.sd5s(w.f)
e.sd2H(w.r)
e.sQJ(w.w)
x=A.dD(d)
e.sc0(x==null?C.U:x)}}
B.bxG.prototype={
sd5u(d){if(d===this.A)return
this.A=d
this.ae()},
sd5s(d){if(d==this.a5)return
this.a5=d
this.ae()},
sd2H(d){if(d===this.ak)return
this.ak=d
this.ae()},
sQJ(d){if(d===this.b4)return
this.b4=d
this.ae()},
sc0(d){if(d===this.bt)return
this.bt=d
this.ae()},
avi(d){var x=d.b,w=this.b4,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.B(u,x,d.c,1/0)},
aTy(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b4?null:d
x=t.a5
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b4)/x:0}u=Math.max(0,w-t.ak)
if(u===0)return null
return t.avi(d).u5(Math.max(s,e-u),0)},
b6(d){var x=this.A$
x=x==null?null:x.Z(C.aU,1/0,x.gb5())
return x==null?0:x},
b0(d){var x=this.A$
x=x==null?null:x.Z(C.at,1/0,x.gaD())
return x==null?0:x},
aU(d){var x=this.A$
x=x==null?null:x.Z(C.bf,Math.max(d,this.b4),x.gbf())
return x==null?0:x},
aZ(d){var x=this.A$
x=x==null?null:x.Z(C.b9,Math.max(d,this.b4),x.gbc())
return x==null?0:x},
b_D(d,e){var x=this.avi(e),w=d.gc3(),v=d.Z(C.aE,x,w),u=this.aTy(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.Z(C.aE,u,w))},
c8(d){var x=this.A$
if(x==null)return new A.D(A.ad(0,d.a,d.b),A.ad(0,d.c,d.d))
return d.aI(this.b_D(x,d).b)},
h2(d,e){var x=this.A$
if(x==null)return null
return x.ia(this.b_D(x,d).a,e)},
bx(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.P.prototype.ga6.call(u))
u.fy=new A.D(A.ad(0,x.a,x.b),A.ad(0,x.c,x.d))
return}x=y.a
t.bm(u.avi(x.a(A.P.prototype.ga6.call(u))),!0)
w=u.aTy(x.a(A.P.prototype.ga6.call(u)),t.gK().b)
if(w!=null)t.bm(w,!0)
u.fy=x.a(A.P.prototype.ga6.call(u)).aI(t.gK())
v=u.gK().a-t.gK().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.bt===C.C&&v<0?v:0,0)},
gaYU(){var x,w=this.A$
if(w!=null)x=w.gK().a>this.gK().a+1e-10||w.gK().b>this.gK().b+1e-10
else x=!1
return x},
J(d,e){var x,w,v,u=this
if(u.gK().gb2(0)||!u.gaYU()){u.bK.scz(null)
if(!u.gK().gb2(0))u.Gp(d,e)
return}x=u.bK
w=u.cx
w===$&&A.r()
v=u.gK()
x.scz(d.a7B(w,e,new A.y(0,0,0+v.a,0+v.b),A.pq.prototype.gjQ.call(u),x.a))},
Bu(d){var x
if(this.gaYU()){x=this.gK()
x=new A.y(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.bK.scz(null)
this.jC()}}
var z=a.updateTypes(["q(q)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bxG.prototype,"gb5","b6",0)
x(w,"gaD","b0",0)
x(w,"gbf","aU",0)
x(w,"gbc","aZ",0)})();(function inheritance(){var x=a.inherit
x(B.OI,A.b1)
x(B.bxG,A.pq)})()
A.cw(b.typeUniverse,JSON.parse('{"OI":{"b1":[],"aR":[],"b":[]},"bxG":{"I":[],"bC":["I"],"P":[],"aU":[]}}'))
var y={a:A.M("B"),d:A.M("ec"),h:A.M("pC"),w:A.M("cH"),r:A.M("ay<pC>"),F:A.M("ay<cH>"),p:A.M("bxG")}};
(a=>{a["drD71c07nlJWYplmWISVedHiO4Y="]=a.current})($__dart_deferred_initializers__);