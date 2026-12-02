((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,D,F,A={
l39(d){var x,w=$.kaW()
B.iN(d)
x=w.a.get(d)
if(x==null){x=new A.hga(d).$0()
w.Z(0,d,x)
w=x}else w=x
return w},
hga:function hga(d){this.a=d},
hg9:function hg9(){},
WU:function WU(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
cP0:function cP0(d){var _=this
_.f=_.e=_.d=null
_.r=0
_.w=d
_.c=_.a=null},
hg3:function hg3(d,e){this.a=d
this.b=e},
hg2:function hg2(d){this.a=d},
hg8:function hg8(d){this.a=d},
hg5:function hg5(d){this.a=d},
hg4:function hg4(d){this.a=d},
hg6:function hg6(d){this.a=d},
hg7:function hg7(d,e){this.a=d
this.b=e}},C,E,G
J=c[1]
B=c[0]
D=c[2]
F=c[315]
A=a.updateHolder(c[129],A)
C=c[144]
E=c[1137]
G=c[280]
A.WU.prototype={
p(){return new A.cP0(new B.bF(Date.now(),0,!1))}}
A.cP0.prototype={
cI(){var x,w,v=this
v.dr()
x=v.c
x.toString
w=B.k_C(x)
if(w!==v.d){v.d=w
v.e=A.l39(w)}},
ar(d){var x,w=this
w.av(d)
if(d.c!==w.a.c){x=w.f
if(x!=null)x.d2()
w.f=null
w.r=0
w.w=new B.bF(Date.now(),0,!1)}},
bTf(d,e){var x=this
if(e instanceof C.aid&&e.a===404)return
if(x.f!=null||D.q.d3(new B.bF(Date.now(),0,!1).fB(x.w).a,6e7)>=15)return
x.f=B.hv(B.jm(0,0,0,0,D.q.K(x.r+2,2,10)),new A.hg3(x,d))},
l(){var x=this.f
if(x!=null)x.d2()
this.R()},
h(d){return B.k19(new A.hg8(this),this.e,y.z)}}
var z=a.updateTypes(["W1(c,i2<f2<n,n>>)"])
A.hga.prototype={
$0(){var x=0,w=B.an(y.z),v,u=2,t=[],s=this,r,q,p,o,n,m
var $async$$0=B.ao(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:u=4
m=D.zp
x=7
return B.a7(s.a.ch3("assets/media/remote.json"),$async$$0)
case 7:r=m.b02(e,null)
p=y.y
q=p.a(p.a(r).t(0,"slots"))
p=y.w
p=J.kNg(q,new A.hg9(),p,p)
v=p
x=1
break
u=2
x=6
break
case 4:u=3
n=t.pop()
$.kaW().Z(0,s.a,null)
p=y.w
v=B.ap(p,p)
x=1
break
x=6
break
case 3:x=2
break
case 6:case 1:return B.al(v,w)
case 2:return B.ak(t.at(-1),w)}})
return B.am($async$$0,w)},
$S:1450}
A.hg9.prototype={
$2(d,e){return new B.h5(d,B.eG(e),y.F)},
$S:1451}
A.hg3.prototype={
$0(){var x=0,w=B.an(y.v),v,u=this,t
var $async$$0=B.ao(function(d,e){if(d===1)return B.ak(e,w)
for(;;)switch(x){case 0:x=3
return B.a7(new C.aic(u.b,1,null,E.aPw).a7S(),$async$$0)
case 3:t=u.a
if(t.c==null){x=1
break}t.f=null
t.n(new A.hg2(t))
case 1:return B.al(v,w)}})
return B.am($async$$0,w)},
$S:7}
A.hg2.prototype={
$0(){return++this.a.r},
$S:0}
A.hg8.prototype={
$2(d,e){var x,w,v,u=null,t=e.b,s=t==null?u:t.t(0,this.a.a.c)
if(s==null){t=this.a
x=t.a
w=x.c
v=x.e
return C.kUC("assets/media/"+w+".jpg",x.f,new A.hg4(t),v,new A.hg5(t))}t=this.a
x=t.r
w=t.a
v=w.e
w=w.f
return new G.W1(C.ko6(u,u,new C.aic(s,1,u,E.aPw)),new A.hg6(t),new A.hg7(t,s),u,u,v,w,!1,u,!1,new F.ay(s+":"+x,y.q))},
$S:z+0}
A.hg5.prototype={
$4(d,e,f,g){return f==null&&!g?this.a.a.d:e},
$S:652}
A.hg4.prototype={
$3(d,e,f){return this.a.a.d},
$S:653}
A.hg6.prototype={
$4(d,e,f,g){return f==null?this.a.a.d:e},
$S:652}
A.hg7.prototype={
$3(d,e,f){var x=this.a
x.bTf(this.b,e)
return x.a.d},
$S:653};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.du,[A.hga,A.hg3,A.hg2])
x(B.dq,[A.hg9,A.hg8])
w(A.WU,B.k)
w(A.cP0,B.m)
x(B.cO,[A.hg5,A.hg4,A.hg6,A.hg7])})()
B.ck(b.typeUniverse,JSON.parse('{"WU":{"k":[],"b":[]},"cP0":{"m":["WU"]}}'))
var y={F:B.H("h5<n,n>"),z:B.H("f2<n,n>"),y:B.H("f2<n,@>"),w:B.H("n"),q:B.H("ay<n>"),v:B.H("~")};(function lazyInitializers(){var x=a.lazyFinal
x($,"lCk","kaW",()=>B.kH(null,B.H("bk<f2<n,n>>")))})()};
(a=>{a["j2XtzW4Dhivq0yna0VZE+3Uux+s="]=a.current})($__dart_deferred_initializers__);