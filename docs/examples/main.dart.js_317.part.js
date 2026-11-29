((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
tL(d,e,f,g,h,i){var x,w,v=null,u=A.a([d,h],y.u)
if(e!=null&&f!=null)for(x=[e,f],w=0;w<2;++w)u.push(new A.fo(!0,new A.a2(!0,new A.nX(!0,new A.Ab(!1,x[w],v),v),v),v))
return new B.C3(i,g,u,v)},
kgi(d){var x={}
x.a=!1
new B.ef9(x).$1(d)
return x.a},
kgj(d){var x,w,v,u,t,s={},r=y.a.a(A.J.prototype.gZ.call(d)).b
if(!isFinite(r))return!1
s.a=!1
w=d.E
w.e.dg(new B.efc(s))
if(s.a)return w.b.a.c.gTC()
s=w.e
s.toString
v=w.w
v.toString
u=w.x
t=A.cY(null,w.z,1,w.as,s,C.a3,v,w.ax,u,C.mR)
t.c6()
x=t
try{s=x.b.c
return s>r+0.5}finally{x.l()}},
C3:function C3(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
cDd:function cDd(d,e,f){var _=this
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
J8:function J8(d,e,f){this.dr$=d
this.a7$=e
this.a=f},
b4J:function b4J(d,e,f,g,h,i,j,k,l){var _=this
_.E=d
_.U=e
_.a4=f
_.ae=!0
_.vW$=g
_.c4$=h
_.Y$=i
_.bo$=j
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
efk:function efk(){},
efi:function efi(d){this.a=d},
efg:function efg(d){this.a=d},
efh:function efh(d){this.a=d},
eff:function eff(d){this.a=d},
efa:function efa(d,e){this.a=d
this.b=e},
efb:function efb(d){this.a=d},
efd:function efd(d){this.a=d},
efe:function efe(d){this.a=d},
ef9:function ef9(d){this.a=d},
efc:function efc(d){this.a=d},
efj:function efj(d){this.a=d},
boM:function boM(){},
cKU:function cKU(){},
cKV:function cKV(){}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[152],B)
D=c[296]
B.C3.prototype={
is(){return new B.cDd(A.lB(y.b),this,C.eL)},
aB(d){var x=this.e,w=this.f
if(w==null)w=x
w=new B.b4J(x,w,d.u(y.o).w,!1,0,null,null,new A.b3(),A.aT())
w.aA()
return w},
aM(d,e){var x,w=this.e
e.soU(w)
x=this.f
e.sIE(x==null?w:x)
e.sbK(d.u(y.o).w)}}
B.cDd.prototype={}
B.J8.prototype={}
B.b4J.prototype={
soU(d){if(d===this.E)return
this.E=d
this.a8()},
sIE(d){if(d===this.U)return
this.U=d
this.a8()},
sbK(d){if(d===this.a4)return
this.a4=d
this.a8()},
Fe(){this.Op()
this.dg(new B.efk())},
eB(d){if(!(d.b instanceof B.J8))d.b=new B.J8(null,null,C.M)},
aV(d){var x=this.hE()
return C.e.b_(A.fb(x,0,A.i1(2,"count",y.e),A.aE(x).c).h7(0),0,new B.efi(d))},
aK(d){var x=this.hE()
return C.e.b_(A.fb(x,0,A.i1(2,"count",y.e),A.aE(x).c).h7(0),0,new B.efg(d))+this.E},
aI(d){var x=this.hE()
return C.e.b_(A.fb(x,0,A.i1(2,"count",y.e),A.aE(x).c).h7(0),0,new B.efh(d))+this.U},
aN(d){var x=this.hE()
return C.e.b_(A.fb(x,0,A.i1(2,"count",y.e),A.aE(x).c).h7(0),0,new B.eff(d))+this.U},
aBL(d){var x,w,v
if(!isFinite(d))return!1
x=(d-this.E)/2
w=this.hE()
v=A.fb(w,2,null,A.aE(w).c).h7(0)
if(v.length!==0)return C.e.cM(v,new B.efa(d,x))
w=this.hE()
return C.e.cM(A.fb(w,0,A.i1(2,"count",y.e),A.aE(w).c).h7(0),new B.efb(x))},
bY(d){var x,w,v,u,t=this,s=t.hE()
if(A.fb(s,2,null,A.aE(s).c).h7(0).length!==0)return C.t
x=d.b
if(t.aBL(x)){w=A.dL(null,(x-t.E)/2)
s=t.hE()
return d.aR(new A.K(x,C.e.b_(A.fb(s,0,A.i1(2,"count",y.e),A.aE(s).c).h7(0),0,new B.efd(w))))}v=isFinite(x)?x:t.aK(0)
u=A.dL(null,v)
s=t.hE()
return d.aR(new A.K(v,C.e.b_(A.fb(s,0,A.i1(2,"count",y.e),A.aE(s).c).h7(0),t.U,new B.efe(u))))},
bv(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i="RenderBox was not laid out: ",h=j.hE(),g=A.fb(h,0,A.i1(2,"count",y.e),A.aE(h).c).h7(0)
h=y.a
x=h.a(A.J.prototype.gZ.call(j)).b
w=(x-j.E)/2
v=j.aBL(x)
j.ae=v
if(v){for(v=g.length,u=0,t=0;t<g.length;g.length===v||(0,A.F)(g),++t){s=g[t]
s.bn(A.dL(null,w),!0)
r=s.fy
if((r==null?A.O(A.bA(i+A.aM(s).D(0)+"#"+A.ch(s))):r).b>u)u=r.b}v=!C.e.cG(g,B.kAS())
j.ae=v
if(v){for(v=D.ak(g,0,y.g),r=J.Z(v.a),v=v.b,q=new D.aj(r,v),p=y.y;q.B();){o=q.c
o=o>=0?new A.w(v+o,r.gK()):A.O(A.a7())
s=o.b
n=s.fy
if((n==null?A.O(A.bA(i+A.aM(s).D(0)+"#"+A.ch(s))):n).b<u)s.bn(A.dL(u,w),!0)
m=o.a*(w+j.E)
o=s.b
o.toString
p.a(o)
o.a=new A.t(j.a4===C.E?x-m-w:m,0)}j.fy=h.a(A.J.prototype.gZ.call(j)).aR(new A.K(x,u))
return}}l=isFinite(x)?x:j.aK(0)
for(v=D.ak(g,0,y.g),r=J.Z(v.a),v=v.b,q=new D.aj(r,v),p=y.y,k=0;q.B();){o=q.c
o=o>=0?new A.w(v+o,r.gK()):A.O(A.a7())
s=o.b
if(o.a>0)k+=j.U
s.bn(A.dL(null,l),!0)
o=s.b
o.toString
p.a(o).a=new A.t(0,k)
o=s.fy
k+=(o==null?A.O(A.bA(i+A.aM(s).D(0)+"#"+A.ch(s))):o).b}j.fy=h.a(A.J.prototype.gZ.call(j)).aR(new A.K(l,k))},
cO(d,e){var x,w,v,u,t
for(x=this.hE(),x=A.fb(x,0,A.i1(2,"count",y.e),A.aE(x).c).h7(0),w=A.aE(x).k("cO<1>"),x=new A.cO(x,w),x=new A.cB(x,x.gab(0),w.k("cB<bS.E>")),v=y.y,w=w.k("bS.E");x.B();){u=x.d
if(u==null)u=w.a(u)
t=u.b
t.toString
if(d.ix(new B.efj(u),v.a(t).a,e))return!0}return!1},
jh(d){var x=this.hE()
return C.e.dt(A.fb(x,0,A.i1(2,"count",y.e),A.aE(x).c).h7(0),d)},
M(d,e){var x,w,v,u,t,s,r,q
for(x=this.hE(),x=A.fb(x,0,A.i1(2,"count",y.e),A.aE(x).c).h7(0),w=x.length,v=y.y,u=e.a,t=e.b,s=0;s<x.length;x.length===w||(0,A.F)(x),++s){r=x[s]
q=r.b
q.toString
q=v.a(q).a
d.f5(r,new A.t(q.a+u,q.b+t))}}}
B.boM.prototype={
aE(d){var x,w,v
this.dF(d)
x=this.Y$
for(w=y.y;x!=null;){x.aE(d)
v=x.b
v.toString
x=w.a(v).a7$}},
an(){var x,w,v
this.dA()
x=this.Y$
for(w=y.y;x!=null;){x.an()
v=x.b
v.toString
x=w.a(v).a7$}}}
B.cKU.prototype={}
B.cKV.prototype={
aE(d){this.b72(d)
$.hq.hM$.a.I(0,this.gpr())},
an(){$.hq.hM$.a.ao(0,this.gpr())
this.b73()}}
var z=a.updateTypes(["q(q)","x(J)"])
B.efk.prototype={
$1(d){d.a8()
d.dg(this)},
$S:25}
B.efi.prototype={
$2(d,e){var x=this.a
return d>e.a0(C.aY,x,e.gb5())?d:e.a0(C.aY,x,e.gb5())},
$S:28}
B.efg.prototype={
$2(d,e){return d+e.a0(C.al,this.a,e.gaw())},
$S:28}
B.efh.prototype={
$2(d,e){return d+e.a0(C.b9,this.a,e.gbg())},
$S:28}
B.eff.prototype={
$2(d,e){return d+e.a0(C.b4,this.a,e.gbc())},
$S:28}
B.efa.prototype={
$1(d){d.bn(new A.A(0,this.a,0,1/0),!0)
return d.gF().a<=this.b+0.5},
$S:228}
B.efb.prototype={
$1(d){return d.a0(C.al,1/0,d.gaw())<=this.a+0.5},
$S:228}
B.efd.prototype={
$2(d,e){var x=e.a0(C.aB,this.a,e.gc9()).b
return x>d?x:d},
$S:28}
B.efe.prototype={
$2(d,e){return d+e.a0(C.aB,this.a,e.gc9()).b},
$S:28}
B.ef9.prototype={
$1(d){var x=this.a
if(x.a)return
if(d instanceof A.po&&B.kgj(d)){x.a=!0
return}d.dg(this)},
$S:25}
B.efc.prototype={
$1(d){var x=d instanceof D.uJ
this.a.a=x
return!x},
$S:264}
B.efj.prototype={
$2(d,e){return this.a.cY(d,e)},
$S:18};(function aliases(){var x=B.boM.prototype
x.b72=x.aE
x.b73=x.an})();(function installTearOffs(){var x=a._static_1,w=a._instance_1u
x(B,"kAS","kgi",1)
var v
w(v=B.b4J.prototype,"gb5","aV",0)
w(v,"gaw","aK",0)
w(v,"gbg","aI",0)
w(v,"gbc","aN",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(B.C3,A.dc)
v(B.cDd,A.rI)
v(B.J8,A.dx)
v(B.boM,A.z)
v(B.cKU,B.boM)
v(B.cKV,B.cKU)
v(B.b4J,B.cKV)
u(A.ck,[B.efk,B.efa,B.efb,B.ef9,B.efc])
u(A.d8,[B.efi,B.efg,B.efh,B.eff,B.efd,B.efe,B.efj])
x(B.boM,A.aq)
w(B.cKU,A.bb)
x(B.cKV,A.zT)})()
A.bP(b.typeUniverse,JSON.parse('{"C3":{"dc":[],"aV":[],"b":[]},"J8":{"dx":["z"],"dM":[],"eK":["z"],"el":[]},"cDd":{"eq":[],"ep":[],"c":[]},"b4J":{"bb":["z","J8"],"z":[],"aq":["z","J8"],"J":[],"aW":[],"aq.1":"J8","bb.1":"J8","bb.0":"z","aq.0":"z"}}'))
var y={a:A.G("A"),o:A.G("dn"),b:A.G("ep"),u:A.G("p<b>"),g:A.G("z"),y:A.G("J8"),e:A.G("v")}};
(a=>{a["kD0wDzoOwtHV5C9Ky7XoUugnbXQ="]=a.current})($__dart_deferred_initializers__);