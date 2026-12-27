((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={cog:function cog(d,e,f,g,h,i,j){var _=this
_.v=null
_.a2=d
_.ad=e
_.b0=f
_.bC=_.bo=null
_.c8=g
_.v$=h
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
_.dx=$},iyI:function iyI(d){this.a=d},
cQ(d,e,f){return new B.jv(f,d,e,null)},
jv:function jv(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g}},E,D
A=c[0]
C=c[2]
B=a.updateHolder(c[426],B)
E=c[430]
D=c[448]
B.cog.prototype={
bdg(d){switch(d.a){case 6:return!0
case 1:case 2:case 0:case 4:case 3:case 5:return!1}},
sBN(d){var x=this,w=x.a2
if(w===d)return
x.a2=d
if(x.bdg(w)||x.bdg(d))x.ae()
else{x.bC=x.bo=null
x.bf()}},
sjp(d){var x=this
if(x.ad.j(0,d))return
x.ad=d
x.v=x.bC=x.bo=null
x.bf()},
sck(d){var x=this
if(x.b0==d)return
x.b0=d
x.v=x.bC=x.bo=null
x.bf()},
c7(d){var x,w=this.v$
if(w!=null){x=w.a0(C.aD,D.cp,w.gc0())
switch(this.a2.a){case 6:return d.aL(new A.D(0,d.b,0,d.d).a_o(x))
case 1:case 2:case 0:case 4:case 3:case 5:return d.a_o(x)}}else return new A.F(A.af(0,d.a,d.b),A.af(0,d.c,d.d))},
h5(d,e){var x=this.v$
return x==null?null:x.i7(D.cp,e)},
bx(){var x,w,v=this,u=v.v$
if(u!=null){u.br(D.cp,!0)
switch(v.a2.a){case 6:u=y.a
x=u.a(A.S.prototype.ga6.call(v))
w=new A.D(0,x.b,0,x.d).a_o(v.v$.gH())
v.fy=u.a(A.S.prototype.ga6.call(v)).aL(w)
break
case 1:case 2:case 0:case 4:case 3:case 5:v.fy=y.a.a(A.S.prototype.ga6.call(v)).a_o(v.v$.gH())
break}v.bC=v.bo=null}else{u=y.a.a(A.S.prototype.ga6.call(v))
v.fy=new A.F(A.af(0,u.a,u.b),A.af(0,u.c,u.d))}},
aPK(){var x,w,v,u,t,s,r,q,p,o,n=this
if(n.bC!=null)return
if(n.v$==null){n.bo=!1
n.bC=A.jg()}else{x=n.v
if(x==null)x=n.v=n.ad.a5(n.b0)
w=n.v$.gH()
v=E.rB6(n.a2,w,n.gH())
u=v.b
t=v.a
s=w.a
r=w.b
q=x.UP(t,new A.x(0,0,0+s,0+r))
p=n.gH()
o=x.UP(u,new A.x(0,0,0+p.a,0+p.b))
p=q.a
n.bo=q.c-p<s||q.d-q.b<r
r=A.qy(o.a,o.b,0)
r.n7(u.a/t.a,u.b/t.b,1,1)
r.ir(-p,-q.b,0,1)
n.bC=r}},
bnn(d,e){var x,w,v,u,t=this,s=t.bC
s.toString
x=A.X8(s)
if(x==null){s=t.cx
s===$&&A.r()
w=t.bC
w.toString
v=A.l4.prototype.gj9.call(t)
u=t.ch.a
return d.wh(s,e,w,v,u instanceof A.wn?u:null)}else t.iL(d,e.av(0,x))
return null},
J(d,e){var x,w,v,u,t=this
if(t.v$==null||t.gH().gb5(0)||t.v$.gH().gb5(0))return
t.aPK()
x=t.bo
x.toString
if(x&&t.c8!==C.K){x=t.cx
x===$&&A.r()
w=t.gH()
v=t.ch
u=v.a
u=u instanceof A.nv?u:null
v.sc_(d.yz(x,e,new A.x(0,0,0+w.a,0+w.b),t.gcN_(),t.c8,u))}else t.ch.sc_(t.bnn(d,e))},
cM(d,e){var x,w=this
if(!w.gH().gb5(0)){x=w.v$
x=x==null?null:x.gH().gb5(0)
x=x===!0}else x=!0
if(x)return!1
w.aPK()
return d.vV(new B.iyI(w),e,w.bC)},
v3(d){return!this.gH().gb5(0)&&!d.gH().gb5(0)},
hM(d,e){var x
if(!(!this.gH().gb5(0)&&!d.gH().gb5(0)))e.axB()
else{this.aPK()
x=this.bC
x.toString
e.ih(x)}}}
B.jv.prototype={
aI(d){var x=null,w=A.dQ(d),v=new A.av(x,y.p)
v.an(x,y.d)
v=new B.cog(this.e,this.f,w,C.K,x,new A.b0(),v)
v.aH()
v.sbh(x)
return v},
aU(d,e){e.sBN(this.e)
e.sjp(this.f)
e.sck(A.dQ(d))
if(C.K!==e.c8){e.c8=C.K
e.bf()
e.dV()}}}
var z=a.updateTypes(["wn?(wY,q)"])
B.iyI.prototype={
$2(d,e){return this.a.zN(d,e)},
$S:19};(function installTearOffs(){var x=a._instance_2u
x(B.cog.prototype,"gcN_","bnn",0)})();(function inheritance(){var x=a.inherit
x(B.cog,A.bZ)
x(B.iyI,A.dR)
x(B.jv,A.b_)})()
A.cq(b.typeUniverse,JSON.parse('{"cog":{"bZ":[],"H":[],"bz":["H"],"S":[],"aU":[]},"jv":{"b_":[],"aT":[],"b":[]}}'))
var y={a:A.M("D"),d:A.M("cH"),p:A.M("av<cH>")}};
(a=>{a["AbVmKt1rE4bkRVAX8AMwXjLhsow="]=a.current})($__dart_deferred_initializers__);