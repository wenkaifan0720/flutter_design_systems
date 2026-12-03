((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
vr(d,e,f,g,h,i){var x,w,v=null,u=A.a([d,h],y.u)
if(e!=null&&f!=null)for(x=[e,f],w=0;w<2;++w)u.push(new A.fK(!0,new A.a2(!0,new A.pH(!0,new A.Cw(!1,x[w],v),v),v),v))
return new B.GF(i,g,u,v)},
lku(d){var x={}
x.a=!1
new B.eNA(x).$1(d)
return x.a},
lkv(d){var x,w,v,u,t,s={},r=y.a.a(A.M.prototype.ga5.call(d)).b
if(!isFinite(r))return!1
s.a=!1
w=d.F
w.e.dL(new B.eND(s))
if(s.a)return w.b.a.c.gWQ()
s=w.e
s.toString
v=w.w
v.toString
u=w.x
t=A.db(null,w.z,1,w.as,s,C.a5,v,w.ax,u,C.nq)
t.cd()
x=t
try{s=x.b.c
return s>r+0.5}finally{x.l()}},
GF:function GF(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
cZP:function cZP(d,e,f){var _=this
_.p1=$
_.p2=d
_.c=_.b=_.a=_.CW=_.ay=null
_.d=$
_.e=e
_.r=_.f=null
_.w=f
_.z=_.y=null
_.Q=!1
_.as=!0
_.at=!1},
OC:function OC(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
bjL:function bjL(d,e,f,g,h,i,j,k,l){var _=this
_.F=d
_.X=e
_.a6=f
_.ad=!0
_.qf$=g
_.co$=h
_.a3$=i
_.bA$=j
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
_.dx=$},
eNL:function eNL(){},
eNJ:function eNJ(d){this.a=d},
eNH:function eNH(d){this.a=d},
eNI:function eNI(d){this.a=d},
eNG:function eNG(d){this.a=d},
eNB:function eNB(d,e){this.a=d
this.b=e},
eNC:function eNC(d){this.a=d},
eNE:function eNE(d){this.a=d},
eNF:function eNF(d){this.a=d},
eNA:function eNA(d){this.a=d},
eND:function eND(d){this.a=d},
eNK:function eNK(d){this.a=d},
bFj:function bFj(){},
d73:function d73(){},
d74:function d74(){}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[161],B)
D=c[320]
B.GF.prototype={
jd(){return new B.cZP(A.nm(y.b),this,C.f4)},
aJ(d){var x=this.e,w=this.f
if(w==null)w=x
w=new B.bjL(x,w,d.q(y.o).w,!1,0,null,null,new A.ba(),A.aW())
w.aH()
return w},
aW(d,e){var x,w=this.e
e.snX(w)
x=this.f
e.sDA(x==null?w:x)
e.sbR(d.q(y.o).w)}}
B.cZP.prototype={}
B.OC.prototype={}
B.bjL.prototype={
snX(d){if(d===this.F)return
this.F=d
this.af()},
sDA(d){if(d===this.X)return
this.X=d
this.af()},
sbR(d){if(d===this.a6)return
this.a6=d
this.af()},
Ho(){this.R0()
this.dL(new B.eNL())},
f0(d){if(!(d.b instanceof B.OC))d.b=new B.OC(null,null,C.N)},
b5(d){var x=this.io()
return C.e.b2(A.fk(x,0,A.iq(2,"count",y.e),A.aF(x).c).hR(0),0,new B.eNJ(d))},
aY(d){var x=this.io()
return C.e.b2(A.fk(x,0,A.iq(2,"count",y.e),A.aF(x).c).hR(0),0,new B.eNH(d))+this.F},
aU(d){var x=this.io()
return C.e.b2(A.fk(x,0,A.iq(2,"count",y.e),A.aF(x).c).hR(0),0,new B.eNI(d))+this.X},
aX(d){var x=this.io()
return C.e.b2(A.fk(x,0,A.iq(2,"count",y.e),A.aF(x).c).hR(0),0,new B.eNG(d))+this.X},
aHA(d){var x,w,v
if(!isFinite(d))return!1
x=(d-this.F)/2
w=this.io()
v=A.fk(w,2,null,A.aF(w).c).hR(0)
if(v.length!==0)return C.e.cQ(v,new B.eNB(d,x))
w=this.io()
return C.e.cQ(A.fk(w,0,A.iq(2,"count",y.e),A.aF(w).c).hR(0),new B.eNC(x))},
cg(d){var x,w,v,u,t=this,s=t.io()
if(A.fk(s,2,null,A.aF(s).c).hR(0).length!==0)return C.t
x=d.b
if(t.aHA(x)){w=A.dh(null,(x-t.F)/2)
s=t.io()
return d.aI(new A.z(x,C.e.b2(A.fk(s,0,A.iq(2,"count",y.e),A.aF(s).c).hR(0),0,new B.eNE(w))))}v=isFinite(x)?x:t.aY(0)
u=A.dh(null,v)
s=t.io()
return d.aI(new A.z(v,C.e.b2(A.fk(s,0,A.iq(2,"count",y.e),A.aF(s).c).hR(0),t.X,new B.eNF(u))))},
bF(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i="RenderBox was not laid out: ",h=j.io(),g=A.fk(h,0,A.iq(2,"count",y.e),A.aF(h).c).hR(0)
h=y.a
x=h.a(A.M.prototype.ga5.call(j)).b
w=(x-j.F)/2
v=j.aHA(x)
j.ad=v
if(v){for(v=g.length,u=0,t=0;t<g.length;g.length===v||(0,A.K)(g),++t){s=g[t]
s.bB(A.dh(null,w),!0)
r=s.fy
if((r==null?A.O(A.bW(i+A.aS(s).I(0)+"#"+A.cN(s))):r).b>u)u=r.b}v=!C.e.cu(g,B.lLD())
j.ad=v
if(v){for(v=D.ad(g,0,y.g),r=J.a0(v.a),v=v.b,q=new D.ac(r,v),p=y.y;q.B();){o=q.c
o=o>=0?new A.B(v+o,r.gL()):A.O(A.a6())
s=o.b
n=s.fy
if((n==null?A.O(A.bW(i+A.aS(s).I(0)+"#"+A.cN(s))):n).b<u)s.bB(A.dh(u,w),!0)
m=o.a*(w+j.F)
o=s.b
o.toString
p.a(o)
o.a=new A.t(j.a6===C.J?x-m-w:m,0)}j.fy=h.a(A.M.prototype.ga5.call(j)).aI(new A.z(x,u))
return}}l=isFinite(x)?x:j.aY(0)
for(v=D.ad(g,0,y.g),r=J.a0(v.a),v=v.b,q=new D.ac(r,v),p=y.y,k=0;q.B();){o=q.c
o=o>=0?new A.B(v+o,r.gL()):A.O(A.a6())
s=o.b
if(o.a>0)k+=j.X
s.bB(A.dh(null,l),!0)
o=s.b
o.toString
p.a(o).a=new A.t(0,k)
o=s.fy
k+=(o==null?A.O(A.bW(i+A.aS(s).I(0)+"#"+A.cN(s))):o).b}j.fy=h.a(A.M.prototype.ga5.call(j)).aI(new A.z(l,k))},
d5(d,e){var x,w,v,u,t
for(x=this.io(),x=A.fk(x,0,A.iq(2,"count",y.e),A.aF(x).c).hR(0),w=A.aF(x).k("d5<1>"),x=new A.d5(x,w),x=new A.cV(x,x.gag(0),w.k("cV<cf.E>")),v=y.y,w=w.k("cf.E");x.B();){u=x.d
if(u==null)u=w.a(u)
t=u.b
t.toString
if(d.jc(new B.eNK(u),v.a(t).a,e))return!0}return!1},
kg(d){var x=this.io()
return C.e.e0(A.fk(x,0,A.iq(2,"count",y.e),A.aF(x).c).hR(0),d)},
U(d,e){var x,w,v,u,t,s,r,q
for(x=this.io(),x=A.fk(x,0,A.iq(2,"count",y.e),A.aF(x).c).hR(0),w=x.length,v=y.y,u=e.a,t=e.b,s=0;s<x.length;x.length===w||(0,A.K)(x),++s){r=x[s]
q=r.b
q.toString
q=v.a(q).a
d.fw(r,new A.t(q.a+u,q.b+t))}}}
B.bFj.prototype={
aR(d){var x,w,v
this.dR(d)
x=this.a3$
for(w=y.y;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ae$}},
az(){var x,w,v
this.dQ()
x=this.a3$
for(w=y.y;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ae$}}}
B.d73.prototype={}
B.d74.prototype={
aR(d){this.beu(d)
$.ie.ij$.a.D(0,this.gqy())},
az(){$.ie.ij$.a.av(0,this.gqy())
this.bev()}}
var z=a.updateTypes(["q(q)","A(M)"])
B.eNL.prototype={
$1(d){d.af()
d.dL(this)},
$S:30}
B.eNJ.prototype={
$2(d,e){var x=this.a
return d>e.a8(C.b_,x,e.gbe())?d:e.a8(C.b_,x,e.gbe())},
$S:29}
B.eNH.prototype={
$2(d,e){return d+e.a8(C.ap,this.a,e.gaG())},
$S:29}
B.eNI.prototype={
$2(d,e){return d+e.a8(C.bd,this.a,e.gbs())},
$S:29}
B.eNG.prototype={
$2(d,e){return d+e.a8(C.b9,this.a,e.gbj())},
$S:29}
B.eNB.prototype={
$1(d){d.bB(new A.E(0,this.a,0,1/0),!0)
return d.gJ().a<=this.b+0.5},
$S:203}
B.eNC.prototype={
$1(d){return d.a8(C.ap,1/0,d.gaG())<=this.a+0.5},
$S:203}
B.eNE.prototype={
$2(d,e){var x=e.a8(C.aI,this.a,e.gcr()).b
return x>d?x:d},
$S:29}
B.eNF.prototype={
$2(d,e){return d+e.a8(C.aI,this.a,e.gcr()).b},
$S:29}
B.eNA.prototype={
$1(d){var x=this.a
if(x.a)return
if(d instanceof A.ro&&B.lkv(d)){x.a=!0
return}d.dL(this)},
$S:30}
B.eND.prototype={
$1(d){var x=d instanceof D.r0
this.a.a=x
return!x},
$S:248}
B.eNK.prototype={
$2(d,e){return this.a.dl(d,e)},
$S:22};(function aliases(){var x=B.bFj.prototype
x.beu=x.aR
x.bev=x.az})();(function installTearOffs(){var x=a._static_1,w=a._instance_1u
x(B,"lLD","lku",1)
var v
w(v=B.bjL.prototype,"gbe","b5",0)
w(v,"gaG","aY",0)
w(v,"gbs","aU",0)
w(v,"gbj","aX",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(B.GF,A.ds)
v(B.cZP,A.w2)
v(B.OC,A.dI)
v(B.bFj,A.D)
v(B.d73,B.bFj)
v(B.d74,B.d73)
v(B.bjL,B.d74)
u(A.cT,[B.eNL,B.eNB,B.eNC,B.eNA,B.eND])
u(A.dr,[B.eNJ,B.eNH,B.eNI,B.eNG,B.eNE,B.eNF,B.eNK])
x(B.bFj,A.as)
w(B.d73,A.bl)
x(B.d74,A.Ei)})()
A.cj(b.typeUniverse,JSON.parse('{"GF":{"ds":[],"aZ":[],"b":[]},"OC":{"dI":["D"],"dS":[],"eW":["D"],"eu":[]},"cZP":{"eF":[],"eE":[],"c":[]},"bjL":{"bl":["D","OC"],"D":[],"as":["D","OC"],"M":[],"b1":[],"as.1":"OC","bl.1":"OC","bl.0":"D","as.0":"D"}}'))
var y={a:A.I("E"),o:A.I("dJ"),b:A.I("eE"),u:A.I("p<b>"),g:A.I("D"),y:A.I("OC"),e:A.I("x")}};
(a=>{a["ZjIoQ4J6VkMPFh3VJ5j6naDSL58="]=a.current})($__dart_deferred_initializers__);