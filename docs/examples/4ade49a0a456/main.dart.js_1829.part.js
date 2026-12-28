((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
jb(d,e,f,g,h){return new B.WN(h,g,e,f,d,null)},
WN:function WN(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
cqW:function cqW(d,e,f,g,h,i,j,k,l){var _=this
_.u=d
_.a5=e
_.ai=f
_.b3=g
_.bH=h
_.bT=i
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
B=a.updateHolder(c[295],B)
B.WN.prototype={
aI(d){var x,w,v=this,u=null,t=A.ev(d)
if(t==null)t=C.V
x=new A.as(u,y.r)
x.ap(u,y.h)
w=new A.as(u,y.F)
w.ap(u,y.w)
w=new B.cqW(v.e,v.f,v.r,v.w,t,x,u,new A.b2(),w)
w.aH()
w.sbl(u)
return w},
b_(d,e){var x,w=this
y.p.a(e)
e.se9Q(w.e)
e.se9O(w.f)
e.se7a(w.r)
e.sa_4(w.w)
x=A.ev(d)
e.scX(x==null?C.V:x)}}
B.cqW.prototype={
se9Q(d){if(d===this.u)return
this.u=d
this.aq()},
se9O(d){if(d==this.a5)return
this.a5=d
this.aq()},
se7a(d){if(d===this.ai)return
this.ai=d
this.aq()},
sa_4(d){if(d===this.b3)return
this.b3=d
this.aq()},
scX(d){if(d===this.bH)return
this.bH=d
this.aq()},
aO6(d){var x=d.b,w=this.b3,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.C(u,x,d.c,1/0)},
bgh(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b3?null:d
x=t.a5
if(x==null)w=t.u
else{v=d.b
w=v<1/0?Math.max(v,t.b3)/x:0}u=Math.max(0,w-t.ai)
if(u===0)return null
return t.aO6(d).wp(Math.max(s,e-u),0)},
bf(d){var x=this.u$
x=x==null?null:x.a3(C.aZ,1/0,x.gb5())
return x==null?0:x},
b6(d){var x=this.u$
x=x==null?null:x.a3(C.aA,1/0,x.gaM())
return x==null?0:x},
b0(d){var x=this.u$
x=x==null?null:x.a3(C.bN,Math.max(d,this.b3),x.gbp())
return x==null?0:x},
aY(d){var x=this.u$
x=x==null?null:x.a3(C.bm,Math.max(d,this.b3),x.gbd())
return x==null?0:x},
bqU(d,e){var x=this.aO6(e),w=d.gbZ(),v=d.a3(C.aG,x,w),u=this.bgh(e,v.b)
if(u==null)return new A.r(x,v)
return new A.r(u,d.a3(C.aG,u,w))},
c6(d){var x=this.u$
if(x==null)return new A.F(A.al(0,d.a,d.b),A.al(0,d.c,d.d))
return d.aS(this.bqU(x,d).b)},
hT(d,e){var x=this.u$
if(x==null)return null
return x.iJ(this.bqU(x,d).a,e)},
bB(){var x,w,v,u=this,t=u.u$
if(t==null){x=y.a.a(A.X.prototype.ga8.call(u))
u.fy=new A.F(A.al(0,x.a,x.b),A.al(0,x.c,x.d))
return}x=y.a
t.by(u.aO6(x.a(A.X.prototype.ga8.call(u))),!0)
w=u.bgh(x.a(A.X.prototype.ga8.call(u)),t.gI().b)
if(w!=null)t.by(w,!0)
u.fy=x.a(A.X.prototype.ga8.call(u)).aS(t.gI())
v=u.gI().a-t.gI().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.bH===C.I&&v<0?v:0,0)},
gbk5(){var x,w=this.u$
if(w!=null)x=w.gI().a>this.gI().a+1e-10||w.gI().b>this.gI().b+1e-10
else x=!1
return x},
J(d,e){var x,w,v,u=this
if(u.gI().gb8(0)||!u.gbk5()){u.bT.sbE(null)
if(!u.gI().gb8(0))u.Fg(d,e)
return}x=u.bT
w=u.cx
w===$&&A.q()
v=u.gI()
x.sbE(d.Cs(w,e,new A.y(0,0,0+v.a,0+v.b),A.oq.prototype.ghQ.call(u),x.a))},
wr(d){var x
if(this.gbk5()){x=this.gI()
x=new A.y(0,0,0+x.a,0+x.b)}else x=null
return x},
n(){this.bT.sbE(null)
this.jI()}}
var z=a.updateTypes(["o(o)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.cqW.prototype,"gb5","bf",0)
x(w,"gaM","b6",0)
x(w,"gbp","b0",0)
x(w,"gbd","aY",0)})();(function inheritance(){var x=a.inherit
x(B.WN,A.b_)
x(B.cqW,A.oq)})()
A.cL(b.typeUniverse,JSON.parse('{"WN":{"b_":[],"aO":[],"b":[]},"cqW":{"G":[],"bE":["G"],"X":[],"aP":[]}}'))
var y={a:A.O("C"),d:A.O("eu"),h:A.O("ma"),w:A.O("cx"),r:A.O("as<ma>"),F:A.O("as<cx>"),p:A.O("cqW")}};
(a=>{a["45Q5LRA7sDoaoBK6EhggTdMk/AU="]=a.current})($__dart_deferred_initializers__);