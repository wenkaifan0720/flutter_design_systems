((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,D,A={kS:function kS(){},
kxG(d){d.q(y.b)
return D.E},
Tk:function Tk(d,e){this.a=d
this.b=e},
bjt:function bjt(d,e){this.a=d
this.b=e},
ciL:function ciL(d,e){this.a=d
this.b=e},
hd:function hd(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.f=h
_.r=i
_.w=j
_.x=k},
Td:function Td(d){this.a=d
this.b=null},
eIZ:function eIZ(d){this.a=d},
eJ_:function eJ_(d,e){this.a=d
this.b=e},
d7_:function d7_(){},
kPP(d){var x=d.cO(y.e)
return x==null?null:x.f},
kPQ(d,e){var x,w,v
if(e<=0)return d
x=new A.emY(e)
w=d.r
v=d.w
return d.asb(w.o7(x.$1(w.d)),v.o7(x.$1(v.d)))},
bdY:function bdY(d,e,f){this.c=d
this.d=e
this.a=f},
emY:function emY(d){this.a=d},
emX:function emX(d,e){this.a=d
this.b=e},
laK(d,e,f,g){var x,w,v,u,t=g==null,s=t?null:g.r
if(s==null)s=D.E
x=t?null:g.f
if(x==null)x=D.E
w=Math.max(s.a,x.a)+f.a+d
v=Math.max(s.b,x.b)+f.b+d
t=Math.max(s.c,x.c)
u=Math.max(s.d,x.d)
return new C.F(w,v,Math.max(w,e.a-(t+f.c+d)),Math.max(v,e.b-(u+f.d+d)))},
kEn(d,e,f,g,h){var x,w=f.a,v=f.c,u=A.b28(d,e,w,v,g),t=A.b28(d,e,w.gYO(),v,g)
if(f.r===B.qi)x=h==null||h>=u-0.5?1/0:h
else{x=f.f
x=h==null?x:Math.min(h,x)}return u<x&&t>u?w.gYO():w},
b28(d,e,f,g,h){var x,w=h===D.N
switch(f.a){case 0:x=e.d-d.d-g
break
case 1:x=d.b-e.b-g
break
case 2:x=w?d.a-e.a-g:e.c-d.c-g
break
case 3:x=w?e.c-d.c-g:d.a-e.a-g
break
default:x=null}return J.D8(x,0,1/0)},
kEm(d,e,f,g,h){var x=A.b28(d,e,f,g,h)
return f===B.ch||f===B.cE?new C.y(e.c-e.a,x):new C.y(x,e.d-e.b)},
m2z(d,e,f,g,h,i,j,a0){var x,w,v,u,t,s,r,q=a0===D.N,p=e.c,o=e.a,n=e.d,m=e.b,l=new C.y(p-o,n-m).i(0,D.r),k=i===B.ch
if(k||i===B.cE){x=k?n+h:m-h-j.b
w=q?o:p-j.a
if(q)o=p-j.a
switch(d.a){case 0:p=w
break
case 1:p=e.gbE().a-j.a/2
break
case 2:p=o
break
default:p=null}if((l||g)&&d!==B.nr){n=f.a
v=p>=n&&p+j.a<=f.c
m=p===w?o:w
u=!v&&m>=n&&m+j.a<=f.c?m:p}else u=p}else{u=i===B.a6h===q?o-h-j.a:p+h
switch(d.a){case 0:p=m
break
case 1:p=e.gbE().b-j.b/2
break
case 2:p=n-j.b
break
default:p=null}if(l&&d!==B.nr){k=f.b
v=p>=k&&p+j.b<=f.d
if(d===B.d5)m=n-j.b
x=!v&&m>=k&&m+j.b<=f.d?m:p}else x=p}t=f.c-j.a
s=f.d-j.b
p=f.a
if(t<p)u=q?p:t
else u=D.i.L(u,p,t)
r=f.b
return new C.r(u,s<r?r:D.i.L(x,r,s))},
bjn:function bjn(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.z=m},
kTl(){var x,w
if(!E.kxB())return!1
E.kxz()
x=E.bjc($.aD.au$.d).c
if(x===F.a64)return!1
w=x===F.a63
if(!w)$.aD.au$.toString
return w}},B,E,F
J=c[1]
C=c[0]
D=c[2]
A=a.updateHolder(c[309],A)
B=c[371]
E=c[312]
F=c[333]
A.kS.prototype={
uL(d,e){return null},
I(d){return"PopEntry canPop: false, onPopInvoked: "+C.ay(this.gckx())}}
A.Tk.prototype={
a8(){return"RawPopoverSide."+this.b},
gYO(){switch(this.a){case 0:var x=B.cE
break
case 1:x=B.ch
break
case 2:x=B.TE
break
case 3:x=B.a6h
break
default:x=null}return x}}
A.bjt.prototype={
a8(){return"RawPopoverAlign."+this.b}}
A.ciL.prototype={
a8(){return"RawPopoverFit."+this.b}}
A.hd.prototype={
i(d,e){var x=this
if(e==null)return!1
return e instanceof A.hd&&e.a===x.a&&e.b===x.b&&e.c===x.c&&e.d===x.d&&e.f===x.f&&e.r===x.r&&e.w===x.w&&e.x===x.x},
ga3(d){var x=this
return C.aE(x.a,x.b,x.c,x.d,!0,x.f,x.r,x.w,x.x,D.a,D.a,D.a,D.a,D.a,D.a,D.a,D.a,D.a,D.a,D.a)}}
A.Td.prototype={
oN(d){var x=this
if(d==x.b)return
x.pQ()
if(d==null)return
d.b6E(x)
x.b=d
$.kxw.push(x)},
pQ(){var x=this,w=x.b
if(w!=null)w.axM(x)
x.b=null
D.e.aC($.kxw,x)},
ga70(){return B.b52},
uL(d,e){var x=this.b
if(d||x==null)return
if(D.e.avi($.kxw,new A.eIZ(x))!==this)return
C.kL(new A.eJ_(this,x))}}
A.d7_.prototype={
gt(){return!1},
ap(d){},
a1(d){},
$iZ:1}
A.bdY.prototype={
h(d){var x=A.kPP(d)
if(x==null)return this.d.$2(d,0)
return new C.bx(new A.emX(this,x),null,x,null)}}
A.bjn.prototype={
lV(d){var x,w,v,u,t=this,s=t.r
if(s.w){x=t.f
x=x===B.ch||x===B.cE}else x=!1
if(!x){s=t.x
return new C.E(0,s.a,0,s.b)}x=t.b
x=x.c-x.a
w=t.x
v=w.a
u=D.i.L(x,0,v)
return new C.E(u,D.i.L(Math.max(x,s.x),u,v),0,w.b)},
lx(d,e){var x,w,v,u,t=this,s=t.z
if(s!=null)x=s.$1(e)
else{w=t.r
w=w.w&&w.b===B.d5
v=t.r
x=A.m2z(v.b,t.b,t.c,w,v.c,t.f,e,t.w)}w=t.y
if(w!=null){v=x.a
u=x.b
w.st(new C.F(v,u,v+e.a,u+e.b))}return x},
jU(d){var x=this
return!x.b.i(0,d.b)||!x.c.i(0,d.c)||!J.z(x.d,d.d)||!J.z(x.e,d.e)||x.f!==d.f||!x.r.i(0,d.r)||x.w!==d.w||!x.x.i(0,d.x)||x.y!=d.y||!J.z(x.z,d.z)}}
var z=a.updateTypes(["~(A,a0?)","A(Td)"])
A.eIZ.prototype={
$1(d){return d.b===this.a},
$S:z+1}
A.eJ_.prototype={
$0(){var x=this.a
if(x.b===this.b)x.a.$0()},
$S:0}
A.emY.prototype={
$1(d){return Math.max(0,d-this.a)},
$S:4}
A.emX.prototype={
$2(d,e){var x,w=this.a,v=w.c.b
if(v==null)x=null
else{v=v.d
v===$&&C.m()
v=v.gb5()
x=v==null?null:v.c.gb8()}v=x instanceof C.D?this.b.cfA(x):0
return w.d.$2(d,v)},
$S:9};(function installTearOffs(){var x=a._instance_2u
x(A.Td.prototype,"gckx","uL",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a0,[A.kS,A.hd,A.d7_])
x(C.fa,[A.Tk,A.bjt,A.ciL])
w(A.Td,A.kS)
x(C.cS,[A.eIZ,A.emY])
w(A.eJ_,C.dF)
w(A.bdY,C.j)
w(A.emX,C.dH)
w(A.bjn,C.tR)})()
C.ck(b.typeUniverse,JSON.parse('{"lu6":{"aF":[],"aP":[],"b":[]},"Td":{"kS":["a0?"]},"d7_":{"Z":[]},"bdY":{"j":[],"b":[]}}'))
C.jQ(b.typeUniverse,JSON.parse('{"kS":1}'))
var y={e:C.K("bdX"),b:C.K("lu6")};(function constants(){B.b52=new A.d7_()
B.aNE=new E.Cn(7,"drag")
B.d5=new A.bjt(0,"start")
B.nr=new A.bjt(1,"center")
B.wF=new A.bjt(2,"end")
B.d_=new A.ciL(0,"scroll")
B.qi=new A.ciL(1,"whole")
B.ch=new A.Tk(0,"below")
B.cE=new A.Tk(1,"above")
B.TE=new A.Tk(3,"end")
B.a6h=new A.Tk(2,"start")})();(function staticFields(){$.kxw=C.a([],C.K("p<Td>"))})()};
(a=>{a["OowU6RTEYRU7Z6Y/1gu5p1MKkJ0="]=a.current})($__dart_deferred_initializers__);