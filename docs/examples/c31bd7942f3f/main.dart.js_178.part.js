((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
i3(d,e,f,g,h){return new B.P6(h,g,e,f,d,null)},
P6:function P6(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
byz:function byz(d,e,f,g,h,i,j,k,l){var _=this
_.A=d
_.a5=e
_.ak=f
_.b5=g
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
B=a.updateHolder(c[330],B)
B.P6.prototype={
aI(d){var x,w,v=this,u=null,t=A.dD(d)
if(t==null)t=C.U
x=new A.ax(u,y.r)
x.aq(u,y.h)
w=new A.ax(u,y.F)
w.aq(u,y.w)
w=new B.byz(v.e,v.f,v.r,v.w,t,x,u,new A.b4(),w)
w.aH()
w.sbi(u)
return w},
aZ(d,e){var x,w=this
y.p.a(e)
e.sd7Q(w.e)
e.sd7O(w.f)
e.sd4Z(w.r)
e.sR1(w.w)
x=A.dD(d)
e.sc1(x==null?C.U:x)}}
B.byz.prototype={
sd7Q(d){if(d===this.A)return
this.A=d
this.ae()},
sd7O(d){if(d==this.a5)return
this.a5=d
this.ae()},
sd4Z(d){if(d===this.ak)return
this.ak=d
this.ae()},
sR1(d){if(d===this.b5)return
this.b5=d
this.ae()},
sc1(d){if(d===this.bt)return
this.bt=d
this.ae()},
aw_(d){var x=d.b,w=this.b5,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.B(u,x,d.c,1/0)},
aUt(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b5?null:d
x=t.a5
if(x==null)w=t.A
else{v=d.b
w=v<1/0?Math.max(v,t.b5)/x:0}u=Math.max(0,w-t.ak)
if(u===0)return null
return t.aw_(d).uf(Math.max(s,e-u),0)},
b4(d){var x=this.A$
x=x==null?null:x.Z(C.aU,1/0,x.gb6())
return x==null?0:x},
b0(d){var x=this.A$
x=x==null?null:x.Z(C.at,1/0,x.gaF())
return x==null?0:x},
aU(d){var x=this.A$
x=x==null?null:x.Z(C.bf,Math.max(d,this.b5),x.gbf())
return x==null?0:x},
b_(d){var x=this.A$
x=x==null?null:x.Z(C.b8,Math.max(d,this.b5),x.gbc())
return x==null?0:x},
b0A(d,e){var x=this.aw_(e),w=d.gc2(),v=d.Z(C.aE,x,w),u=this.aUt(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.Z(C.aE,u,w))},
c5(d){var x=this.A$
if(x==null)return new A.E(A.ac(0,d.a,d.b),A.ac(0,d.c,d.d))
return d.aK(this.b0A(x,d).b)},
fU(d,e){var x=this.A$
if(x==null)return null
return x.hZ(this.b0A(x,d).a,e)},
bw(){var x,w,v,u=this,t=u.A$
if(t==null){x=y.a.a(A.P.prototype.ga6.call(u))
u.fy=new A.E(A.ac(0,x.a,x.b),A.ac(0,x.c,x.d))
return}x=y.a
t.bn(u.aw_(x.a(A.P.prototype.ga6.call(u))),!0)
w=u.aUt(x.a(A.P.prototype.ga6.call(u)),t.gI().b)
if(w!=null)t.bn(w,!0)
u.fy=x.a(A.P.prototype.ga6.call(u)).aK(t.gI())
v=u.gI().a-t.gI().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.bt===C.B&&v<0?v:0,0)},
gaZQ(){var x,w=this.A$
if(w!=null)x=w.gI().a>this.gI().a+1e-10||w.gI().b>this.gI().b+1e-10
else x=!1
return x},
K(d,e){var x,w,v,u=this
if(u.gI().gb2(0)||!u.gaZQ()){u.bI.scu(null)
if(!u.gI().gb2(0))u.GB(d,e)
return}x=u.bI
w=u.cx
w===$&&A.r()
v=u.gI()
x.scu(d.a82(w,e,new A.x(0,0,0+v.a,0+v.b),A.pb.prototype.gjL.call(u),x.a))},
BM(d){var x
if(this.gaZQ()){x=this.gI()
x=new A.x(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.bI.scu(null)
this.jy()}}
var z=a.updateTypes(["q(q)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.byz.prototype,"gb6","b4",0)
x(w,"gaF","b0",0)
x(w,"gbf","aU",0)
x(w,"gbc","b_",0)})();(function inheritance(){var x=a.inherit
x(B.P6,A.b1)
x(B.byz,A.pb)})()
A.cv(b.typeUniverse,JSON.parse('{"P6":{"b1":[],"aR":[],"b":[]},"byz":{"H":[],"bB":["H"],"P":[],"aU":[]}}'))
var y={a:A.M("B"),d:A.M("ec"),h:A.M("pG"),w:A.M("cG"),r:A.M("ax<pG>"),F:A.M("ax<cG>"),p:A.M("byz")}};
(a=>{a["10RwKTtSXAeM92tU/pxSknq/WV4="]=a.current})($__dart_deferred_initializers__);