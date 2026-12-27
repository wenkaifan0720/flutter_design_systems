((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
is(d,e,f,g,h){return new B.Td(h,g,e,f,d,null)},
Td:function Td(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
bSh:function bSh(d,e,f,g,h,i,j,k,l){var _=this
_.v=d
_.a2=e
_.ad=f
_.b0=g
_.bo=h
_.bC=i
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
B=a.updateHolder(c[382],B)
B.Td.prototype={
aI(d){var x,w,v=this,u=null,t=A.dQ(d)
if(t==null)t=C.T
x=new A.av(u,y.r)
x.an(u,y.h)
w=new A.av(u,y.F)
w.an(u,y.w)
w=new B.bSh(v.e,v.f,v.r,v.w,t,x,u,new A.b0(),w)
w.aH()
w.sbh(u)
return w},
aU(d,e){var x,w=this
y.p.a(e)
e.sdyf(w.e)
e.sdyd(w.f)
e.sdvd(w.r)
e.sVb(w.w)
x=A.dQ(d)
e.sck(x==null?C.T:x)}}
B.bSh.prototype={
sdyf(d){if(d===this.v)return
this.v=d
this.ae()},
sdyd(d){if(d==this.a2)return
this.a2=d
this.ae()},
sdvd(d){if(d===this.ad)return
this.ad=d
this.ae()},
sVb(d){if(d===this.b0)return
this.b0=d
this.ae()},
sck(d){if(d===this.bo)return
this.bo=d
this.ae()},
aEn(d){var x=d.b,w=this.b0,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.D(u,x,d.c,1/0)},
b3v(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b0?null:d
x=t.a2
if(x==null)w=t.v
else{v=d.b
w=v<1/0?Math.max(v,t.b0)/x:0}u=Math.max(0,w-t.ad)
if(u===0)return null
return t.aEn(d).uQ(Math.max(s,e-u),0)},
b8(d){var x=this.v$
x=x==null?null:x.a0(C.aV,1/0,x.gb7())
return x==null?0:x},
b4(d){var x=this.v$
x=x==null?null:x.a0(C.au,1/0,x.gaJ())
return x==null?0:x},
b1(d){var x=this.v$
x=x==null?null:x.a0(C.bk,Math.max(d,this.b0),x.gbm())
return x==null?0:x},
b2(d){var x=this.v$
x=x==null?null:x.a0(C.b6,Math.max(d,this.b0),x.gbg())
return x==null?0:x},
bbK(d,e){var x=this.aEn(e),w=d.gc0(),v=d.a0(C.aD,x,w),u=this.b3v(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a0(C.aD,u,w))},
c7(d){var x=this.v$
if(x==null)return new A.F(A.af(0,d.a,d.b),A.af(0,d.c,d.d))
return d.aL(this.bbK(x,d).b)},
h5(d,e){var x=this.v$
if(x==null)return null
return x.i7(this.bbK(x,d).a,e)},
bx(){var x,w,v,u=this,t=u.v$
if(t==null){x=y.a.a(A.S.prototype.ga6.call(u))
u.fy=new A.F(A.af(0,x.a,x.b),A.af(0,x.c,x.d))
return}x=y.a
t.br(u.aEn(x.a(A.S.prototype.ga6.call(u))),!0)
w=u.b3v(x.a(A.S.prototype.ga6.call(u)),t.gH().b)
if(w!=null)t.br(w,!0)
u.fy=x.a(A.S.prototype.ga6.call(u)).aL(t.gH())
v=u.gH().a-t.gH().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.q(u.bo===C.E&&v<0?v:0,0)},
gb9K(){var x,w=this.v$
if(w!=null)x=w.gH().a>this.gH().a+1e-10||w.gH().b>this.gH().b+1e-10
else x=!1
return x},
J(d,e){var x,w,v,u=this
if(u.gH().gb5(0)||!u.gb9K()){u.bC.sc_(null)
if(!u.gH().gb5(0))u.Jv(d,e)
return}x=u.bC
w=u.cx
w===$&&A.r()
v=u.gH()
x.sc_(d.F0(w,e,new A.x(0,0,0+v.a,0+v.b),A.oW.prototype.gj9.call(u),x.a))},
yh(d){var x
if(this.gb9K()){x=this.gH()
x=new A.x(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.bC.sc_(null)
this.jx()}}
var z=a.updateTypes(["o(o)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.bSh.prototype,"gb7","b8",0)
x(w,"gaJ","b4",0)
x(w,"gbm","b1",0)
x(w,"gbg","b2",0)})();(function inheritance(){var x=a.inherit
x(B.Td,A.b_)
x(B.bSh,A.oW)})()
A.cq(b.typeUniverse,JSON.parse('{"Td":{"b_":[],"aT":[],"b":[]},"bSh":{"H":[],"bz":["H"],"S":[],"aU":[]}}'))
var y={a:A.M("D"),d:A.M("e6"),h:A.M("nv"),w:A.M("cH"),r:A.M("av<nv>"),F:A.M("av<cH>"),p:A.M("bSh")}};
(a=>{a["gWBuXlrD0gwYwcqao0VwQCtmhOk="]=a.current})($__dart_deferred_initializers__);