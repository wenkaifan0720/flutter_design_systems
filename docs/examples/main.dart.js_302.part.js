((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={bjx:function bjx(d,e,f,g,h,i,j){var _=this
_.M=null
_.a9=d
_.aq=e
_.bd=f
_.bO=_.bD=null
_.cI=g
_.G$=h
_.dy=i
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=j
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},eMI:function eMI(d){this.a=d},
dM(d,e,f){return new B.tu(f,d,e,null)},
tu:function tu(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g}},D,E
A=c[0]
C=c[2]
B=a.updateHolder(c[312],B)
D=c[418]
E=c[320]
B.bjx.prototype={
aHB(d){switch(d.a){case 6:return!0
case 1:case 2:case 0:case 4:case 3:case 5:return!1}},
svh(d){var x=this,w=x.a9
if(w===d)return
x.a9=d
if(x.aHB(w)||x.aHB(d))x.af()
else{x.bO=x.bD=null
x.bG()}},
shT(d){var x=this
if(x.aq.i(0,d))return
x.aq=d
x.M=x.bO=x.bD=null
x.bG()},
sbR(d){var x=this
if(x.bd==d)return
x.bd=d
x.M=x.bO=x.bD=null
x.bG()},
cg(d){var x,w=this.G$
if(w!=null){x=w.a8(C.aI,D.bN,w.gcr())
switch(this.a9.a){case 6:return d.aI(new A.E(0,d.b,0,d.d).Oc(x))
case 1:case 2:case 0:case 4:case 3:case 5:return d.Oc(x)}}else return new A.z(A.ai(0,d.a,d.b),A.ai(0,d.c,d.d))},
hV(d,e){var x=this.G$
return x==null?null:x.iA(D.bN,e)},
bF(){var x,w,v=this,u=v.G$
if(u!=null){u.bB(D.bN,!0)
switch(v.a9.a){case 6:u=y.a
x=u.a(A.M.prototype.ga5.call(v))
w=new A.E(0,x.b,0,x.d).Oc(v.G$.gJ())
v.fy=u.a(A.M.prototype.ga5.call(v)).aI(w)
break
case 1:case 2:case 0:case 4:case 3:case 5:v.fy=y.a.a(A.M.prototype.ga5.call(v)).Oc(v.G$.gJ())
break}v.bO=v.bD=null}else{u=y.a.a(A.M.prototype.ga5.call(v))
v.fy=new A.z(A.ai(0,u.a,u.b),A.ai(0,u.c,u.d))}},
apg(){var x,w,v,u,t,s,r,q,p,o,n=this
if(n.bO!=null)return
if(n.G$==null){n.bD=!1
n.bO=A.md()}else{x=n.M
if(x==null)x=n.M=n.aq.Y(n.bd)
w=n.G$.gJ()
v=E.kts(n.a9,w,n.gJ())
u=v.b
t=v.a
s=w.a
r=w.b
q=x.P8(t,new A.F(0,0,0+s,0+r))
p=n.gJ()
o=x.P8(u,new A.F(0,0,0+p.a,0+p.b))
p=q.a
n.bD=q.c-p<s||q.d-q.b<r
r=A.tB(o.a,o.b,0)
r.rY(u.a/t.a,u.b/t.b,1,1)
r.jj(-p,-q.b,0,1)
n.bO=r}},
aOm(d,e){var x,w,v,u,t=this,s=t.bO
s.toString
x=A.XZ(s)
if(x==null){s=t.cx
s===$&&A.m()
w=t.bO
w.toString
v=A.qk.prototype.glQ.call(t)
u=t.ch.a
return d.B9(s,e,w,v,u instanceof A.GP?u:null)}else t.lJ(d,e.aN(0,x))
return null},
U(d,e){var x,w,v,u,t=this
if(t.G$==null||t.gJ().gb_(0)||t.G$.gJ().gb_(0))return
t.apg()
x=t.bD
x.toString
if(x&&t.cI!==C.y){x=t.cx
x===$&&A.m()
w=t.gJ()
v=t.ch
u=v.a
u=u instanceof A.aFT?u:null
v.sda(d.vy(x,e,new A.F(0,0,0+w.a,0+w.b),t.gbPE(),t.cI,u))}else t.ch.sda(t.aOm(d,e))},
d5(d,e){var x,w=this
if(!w.gJ().gb_(0)){x=w.G$
x=x==null?null:x.gJ().gb_(0)
x=x===!0}else x=!0
if(x)return!1
w.apg()
return d.Cs(new B.eMI(w),e,w.bO)},
GD(d){return!this.gJ().gb_(0)&&!d.gJ().gb_(0)},
iF(d,e){var x
if(!(!this.gJ().gb_(0)&&!d.gJ().gb_(0)))e.acr()
else{this.apg()
x=this.bO
x.toString
e.ji(x)}}}
B.tu.prototype={
aJ(d){var x=new B.bjx(this.e,this.f,A.cY(d),C.y,null,new A.ba(),A.aW())
x.aH()
x.sbx(null)
return x},
aW(d,e){e.svh(this.e)
e.shT(this.f)
e.sbR(A.cY(d))
if(C.y!==e.cI){e.cI=C.y
e.bG()
e.d2()}}}
var z=a.updateTypes(["GP?(w5,t)"])
B.eMI.prototype={
$2(d,e){return this.a.LI(d,e)},
$S:22};(function installTearOffs(){var x=a._instance_2u
x(B.bjx.prototype,"gbPE","aOm",0)})();(function inheritance(){var x=a.inherit
x(B.bjx,A.jx)
x(B.eMI,A.dr)
x(B.tu,A.b9)})()
A.cj(b.typeUniverse,JSON.parse('{"bjx":{"D":[],"bC":["D"],"M":[],"b1":[]},"tu":{"b9":[],"aZ":[],"b":[]}}'))
var y={a:A.I("E")}};
(a=>{a["U2CujLvZ24eJX+jbkcfsBizBi7w="]=a.current})($__dart_deferred_initializers__);