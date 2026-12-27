((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
iY(d,e,f,g,h){return new B.X5(h,g,e,f,d,null)},
X5:function X5(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
cdd:function cdd(d,e,f,g,h,i,j,k,l){var _=this
_.u=d
_.a3=e
_.af=f
_.b0=g
_.by=h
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
B.X5.prototype={
aF(d){var x,w,v=this,u=null,t=A.eg(d)
if(t==null)t=C.V
x=new A.as(u,y.r)
x.am(u,y.h)
w=new A.as(u,y.F)
w.am(u,y.w)
w=new B.cdd(v.e,v.f,v.r,v.w,t,x,u,new A.b4(),w)
w.aE()
w.sbg(u)
return w},
aW(d,e){var x,w=this
y.p.a(e)
e.sdYA(w.e)
e.sdYy(w.f)
e.sdVr(w.r)
e.sXI(w.w)
x=A.eg(d)
e.scC(x==null?C.V:x)}}
B.cdd.prototype={
sdYA(d){if(d===this.u)return
this.u=d
this.ah()},
sdYy(d){if(d==this.a3)return
this.a3=d
this.ah()},
sdVr(d){if(d===this.af)return
this.af=d
this.ah()},
sXI(d){if(d===this.b0)return
this.b0=d
this.ah()},
scC(d){if(d===this.by)return
this.by=d
this.ah()},
aKd(d){var x=d.b,w=this.b0,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.A(u,x,d.c,1/0)},
bbq(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b0?null:d
x=t.a3
if(x==null)w=t.u
else{v=d.b
w=v<1/0?Math.max(v,t.b0)/x:0}u=Math.max(0,w-t.af)
if(u===0)return null
return t.aKd(d).w6(Math.max(s,e-u),0)},
bb(d){var x=this.u$
x=x==null?null:x.a1(C.aV,1/0,x.gb3())
return x==null?0:x},
b4(d){var x=this.u$
x=x==null?null:x.a1(C.ay,1/0,x.gaI())
return x==null?0:x},
aU(d){var x=this.u$
x=x==null?null:x.a1(C.bB,Math.max(d,this.b0),x.gbj())
return x==null?0:x},
aV(d){var x=this.u$
x=x==null?null:x.a1(C.bc,Math.max(d,this.b0),x.gb9())
return x==null?0:x},
bkS(d,e){var x=this.aKd(e),w=d.gbU(),v=d.a1(C.aE,x,w),u=this.bbq(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a1(C.aE,u,w))},
bZ(d){var x=this.u$
if(x==null)return new A.F(A.aj(0,d.a,d.b),A.aj(0,d.c,d.d))
return d.aL(this.bkS(x,d).b)},
hI(d,e){var x=this.u$
if(x==null)return null
return x.iK(this.bkS(x,d).a,e)},
bs(){var x,w,v,u=this,t=u.u$
if(t==null){x=y.a.a(A.U.prototype.ga4.call(u))
u.fy=new A.F(A.aj(0,x.a,x.b),A.aj(0,x.c,x.d))
return}x=y.a
t.bn(u.aKd(x.a(A.U.prototype.ga4.call(u))),!0)
w=u.bbq(x.a(A.U.prototype.ga4.call(u)),t.gH().b)
if(w!=null)t.bn(w,!0)
u.fy=x.a(A.U.prototype.ga4.call(u)).aL(t.gH())
v=u.gH().a-t.gH().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.q(u.by===C.E&&v<0?v:0,0)},
gbiC(){var x,w=this.u$
if(w!=null)x=w.gH().a>this.gH().a+1e-10||w.gH().b>this.gH().b+1e-10
else x=!1
return x},
I(d,e){var x,w,v,u=this
if(u.gH().gb1(0)||!u.gbiC()){u.bK.sbB(null)
if(!u.gH().gb1(0))u.J8(d,e)
return}x=u.bK
w=u.cx
w===$&&A.r()
v=u.gH()
x.sbB(d.Dt(w,e,new A.x(0,0,0+v.a,0+v.b),A.pj.prototype.ghJ.call(u),x.a))},
xe(d){var x
if(this.gbiC()){x=this.gH()
x=new A.x(0,0,0+x.a,0+x.b)}else x=null
return x},
m(){this.bK.sbB(null)
this.jF()}}
var z=a.updateTypes(["n(n)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.cdd.prototype,"gb3","bb",0)
x(w,"gaI","b4",0)
x(w,"gbj","aU",0)
x(w,"gb9","aV",0)})();(function inheritance(){var x=a.inherit
x(B.X5,A.b2)
x(B.cdd,A.pj)})()
A.cB(b.typeUniverse,JSON.parse('{"X5":{"b2":[],"aU":[],"b":[]},"cdd":{"H":[],"bD":["H"],"U":[],"aX":[]}}'))
var y={a:A.Q("A"),d:A.Q("eh"),h:A.Q("o9"),w:A.Q("cv"),r:A.Q("as<o9>"),F:A.Q("as<cv>"),p:A.Q("cdd")}};
(a=>{a["h+ASpnQVOHgRyKfSxI6aZfG4MJM="]=a.current})($__dart_deferred_initializers__);