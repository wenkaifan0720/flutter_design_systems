((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
iX(d,e,f,g,h){return new B.WZ(h,g,e,f,d,null)},
WZ:function WZ(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
ccq:function ccq(d,e,f,g,h,i,j,k,l){var _=this
_.u=d
_.a3=e
_.af=f
_.b0=g
_.bz=h
_.bK=i
_.u$=j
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
B=a.updateHolder(c[393],B)
B.WZ.prototype={
aF(d){var x,w,v=this,u=null,t=A.eg(d)
if(t==null)t=C.V
x=new A.au(u,y.r)
x.am(u,y.h)
w=new A.au(u,y.F)
w.am(u,y.w)
w=new B.ccq(v.e,v.f,v.r,v.w,t,x,u,new A.b4(),w)
w.aD()
w.sbh(u)
return w},
aX(d,e){var x,w=this
y.p.a(e)
e.sdXn(w.e)
e.sdXl(w.f)
e.sdUe(w.r)
e.sXx(w.w)
x=A.eg(d)
e.scB(x==null?C.V:x)}}
B.ccq.prototype={
sdXn(d){if(d===this.u)return
this.u=d
this.ah()},
sdXl(d){if(d==this.a3)return
this.a3=d
this.ah()},
sdUe(d){if(d===this.af)return
this.af=d
this.ah()},
sXx(d){if(d===this.b0)return
this.b0=d
this.ah()},
scB(d){if(d===this.bz)return
this.bz=d
this.ah()},
aK4(d){var x=d.b,w=this.b0,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.A(u,x,d.c,1/0)},
bba(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b0?null:d
x=t.a3
if(x==null)w=t.u
else{v=d.b
w=v<1/0?Math.max(v,t.b0)/x:0}u=Math.max(0,w-t.af)
if(u===0)return null
return t.aK4(d).w2(Math.max(s,e-u),0)},
bb(d){var x=this.u$
x=x==null?null:x.a0(C.aV,1/0,x.gb3())
return x==null?0:x},
b4(d){var x=this.u$
x=x==null?null:x.a0(C.ay,1/0,x.gaI())
return x==null?0:x},
aT(d){var x=this.u$
x=x==null?null:x.a0(C.bA,Math.max(d,this.b0),x.gbi())
return x==null?0:x},
aV(d){var x=this.u$
x=x==null?null:x.a0(C.ba,Math.max(d,this.b0),x.gb8())
return x==null?0:x},
bks(d,e){var x=this.aK4(e),w=d.gbU(),v=d.a0(C.aE,x,w),u=this.bba(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a0(C.aE,u,w))},
c_(d){var x=this.u$
if(x==null)return new A.F(A.aj(0,d.a,d.b),A.aj(0,d.c,d.d))
return d.aL(this.bks(x,d).b)},
hH(d,e){var x=this.u$
if(x==null)return null
return x.iK(this.bks(x,d).a,e)},
bs(){var x,w,v,u=this,t=u.u$
if(t==null){x=y.a.a(A.U.prototype.ga4.call(u))
u.fy=new A.F(A.aj(0,x.a,x.b),A.aj(0,x.c,x.d))
return}x=y.a
t.bo(u.aK4(x.a(A.U.prototype.ga4.call(u))),!0)
w=u.bba(x.a(A.U.prototype.ga4.call(u)),t.gH().b)
if(w!=null)t.bo(w,!0)
u.fy=x.a(A.U.prototype.ga4.call(u)).aL(t.gH())
v=u.gH().a-t.gH().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.q(u.bz===C.E&&v<0?v:0,0)},
gbid(){var x,w=this.u$
if(w!=null)x=w.gH().a>this.gH().a+1e-10||w.gH().b>this.gH().b+1e-10
else x=!1
return x},
I(d,e){var x,w,v,u=this
if(u.gH().gb2(0)||!u.gbid()){u.bK.sbC(null)
if(!u.gH().gb2(0))u.J5(d,e)
return}x=u.bK
w=u.cx
w===$&&A.r()
v=u.gH()
x.sbC(d.Dr(w,e,new A.x(0,0,0+v.a,0+v.b),A.pg.prototype.ghI.call(u),x.a))},
xc(d){var x
if(this.gbid()){x=this.gH()
x=new A.x(0,0,0+x.a,0+x.b)}else x=null
return x},
m(){this.bK.sbC(null)
this.jF()}}
var z=a.updateTypes(["n(n)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.ccq.prototype,"gb3","bb",0)
x(w,"gaI","b4",0)
x(w,"gbi","aT",0)
x(w,"gb8","aV",0)})();(function inheritance(){var x=a.inherit
x(B.WZ,A.b2)
x(B.ccq,A.pg)})()
A.cB(b.typeUniverse,JSON.parse('{"WZ":{"b2":[],"aU":[],"b":[]},"ccq":{"H":[],"bC":["H"],"U":[],"aX":[]}}'))
var y={a:A.Q("A"),d:A.Q("eh"),h:A.Q("o5"),w:A.Q("cv"),r:A.Q("au<o5>"),F:A.Q("au<cv>"),p:A.Q("ccq")}};
(a=>{a["aRy4kW+1D0XJVlsbLpv1jVsxkAc="]=a.current})($__dart_deferred_initializers__);