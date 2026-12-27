((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
iW(d,e,f,g,h){return new B.Vf(h,g,e,f,d,null)},
Vf:function Vf(d,e,f,g,h,i){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.c=h
_.a=i},
c3F:function c3F(d,e,f,g,h,i,j,k,l){var _=this
_.v=d
_.a3=e
_.af=f
_.b0=g
_.bp=h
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
B=a.updateHolder(c[389],B)
B.Vf.prototype={
aH(d){var x,w,v=this,u=null,t=A.dZ(d)
if(t==null)t=C.S
x=new A.as(u,y.r)
x.am(u,y.h)
w=new A.as(u,y.F)
w.am(u,y.w)
w=new B.c3F(v.e,v.f,v.r,v.w,t,x,u,new A.b0(),w)
w.aG()
w.sbi(u)
return w},
aV(d,e){var x,w=this
y.p.a(e)
e.sdNn(w.e)
e.sdNl(w.f)
e.sdKe(w.r)
e.sWi(w.w)
x=A.dZ(d)
e.sct(x==null?C.S:x)}}
B.c3F.prototype={
sdNn(d){if(d===this.v)return
this.v=d
this.ae()},
sdNl(d){if(d==this.a3)return
this.a3=d
this.ae()},
sdKe(d){if(d===this.af)return
this.af=d
this.ae()},
sWi(d){if(d===this.b0)return
this.b0=d
this.ae()},
sct(d){if(d===this.bp)return
this.bp=d
this.ae()},
aHL(d){var x=d.b,w=this.b0,v=x<w,u=v&&d.a>=x?w:d.a
if(v)x=w
return new A.C(u,x,d.c,1/0)},
b7V(d,e){var x,w,v,u,t=this,s=d.d
if(!(s<1/0))return null
if(e<=s+1e-10)return d.b<t.b0?null:d
x=t.a3
if(x==null)w=t.v
else{v=d.b
w=v<1/0?Math.max(v,t.b0)/x:0}u=Math.max(0,w-t.af)
if(u===0)return null
return t.aHL(d).vq(Math.max(s,e-u),0)},
b9(d){var x=this.v$
x=x==null?null:x.a0(C.aU,1/0,x.gb7())
return x==null?0:x},
b4(d){var x=this.v$
x=x==null?null:x.a0(C.av,1/0,x.gaJ())
return x==null?0:x},
b1(d){var x=this.v$
x=x==null?null:x.a0(C.bo,Math.max(d,this.b0),x.gbo())
return x==null?0:x},
b2(d){var x=this.v$
x=x==null?null:x.a0(C.b6,Math.max(d,this.b0),x.gbf())
return x==null?0:x},
bgW(d,e){var x=this.aHL(e),w=d.gc_(),v=d.a0(C.aE,x,w),u=this.b7V(e,v.b)
if(u==null)return new A.v(x,v)
return new A.v(u,d.a0(C.aE,u,w))},
c6(d){var x=this.v$
if(x==null)return new A.F(A.am(0,d.a,d.b),A.am(0,d.c,d.d))
return d.aL(this.bgW(x,d).b)},
hp(d,e){var x=this.v$
if(x==null)return null
return x.iz(this.bgW(x,d).a,e)},
bs(){var x,w,v,u=this,t=u.v$
if(t==null){x=y.a.a(A.T.prototype.ga6.call(u))
u.fy=new A.F(A.am(0,x.a,x.b),A.am(0,x.c,x.d))
return}x=y.a
t.bq(u.aHL(x.a(A.T.prototype.ga6.call(u))),!0)
w=u.b7V(x.a(A.T.prototype.ga6.call(u)),t.gH().b)
if(w!=null)t.bq(w,!0)
u.fy=x.a(A.T.prototype.ga6.call(u)).aL(t.gH())
v=u.gH().a-t.gH().a
x=t.b
x.toString
y.d.a(x)
x.a=new A.p(u.bp===C.G&&v<0?v:0,0)},
gbeP(){var x,w=this.v$
if(w!=null)x=w.gH().a>this.gH().a+1e-10||w.gH().b>this.gH().b+1e-10
else x=!1
return x},
I(d,e){var x,w,v,u=this
if(u.gH().gb3(0)||!u.gbeP()){u.bF.sbH(null)
if(!u.gH().gb3(0))u.Kr(d,e)
return}x=u.bF
w=u.cx
w===$&&A.t()
v=u.gH()
x.sbH(d.CE(w,e,new A.x(0,0,0+v.a,0+v.b),A.oM.prototype.gjd.call(u),x.a))},
xj(d){var x
if(this.gbeP()){x=this.gH()
x=new A.x(0,0,0+x.a,0+x.b)}else x=null
return x},
l(){this.bF.sbH(null)
this.jx()}}
var z=a.updateTypes(["o(o)"]);(function installTearOffs(){var x=a._instance_1u
var w
x(w=B.c3F.prototype,"gb7","b9",0)
x(w,"gaJ","b4",0)
x(w,"gbo","b1",0)
x(w,"gbf","b2",0)})();(function inheritance(){var x=a.inherit
x(B.Vf,A.b_)
x(B.c3F,A.oM)})()
A.ci(b.typeUniverse,JSON.parse('{"Vf":{"b_":[],"aS":[],"b":[]},"c3F":{"G":[],"bB":["G"],"T":[],"aV":[]}}'))
var y={a:A.N("C"),d:A.N("e6"),h:A.N("nu"),w:A.N("cE"),r:A.N("as<nu>"),F:A.N("as<cE>"),p:A.N("c3F")}};
(a=>{a["J8vBFVbH2bmiZZaH5KeVUSjeQXA="]=a.current})($__dart_deferred_initializers__);