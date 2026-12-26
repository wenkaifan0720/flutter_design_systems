((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
pS0(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.d0([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
qKY(d,e,f){var x
A:{if(D.cq===d||D.oK===d){x=e-f
break A}if(D.uG===d){x=e-0.5857864376269049*f
break A}if(D.a3T===d||D.a3U===d){x=e
break A}if(D.akh===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
p4Z(d,e){var x,w=B.mT(d,e,0.3333333333333333)
w.toString
x=B.mT(d,e,0.6666666666666666)
x.toString
return new B.d0([d,w,x,e])},
pO2(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.d0([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
pPs(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.pO2(new A.nL_(),new A.nL0(),2)
case 5:return A.pO2(new A.nL1(),new A.nL2(),2)
case 1:return D.efA
case 2:return B.a([A.p4Z(C.kj,C.ds)],y.e)
case 3:return B.a([A.p4Z(C.kj,G.Ah),A.p4Z(G.Ah,C.ds)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cD(x)))
v=new A.nL3()
u=B.a([C.kj],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.q(v.$2(1-(t-1)/x,e),r))
u.push(new B.q(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mT(s,p,0.3333333333333333)
o.toString
n=B.mT(s,p,0.6666666666666666)
n.toString
x.push(new B.d0([s,o,n,p]))}return x}},
qRZ(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.q((i+t)/2,(h+s)/2)
C.d.l_(f,w)
C.d.a9G(f,w,B.a([new B.d0([p,new B.q(r,l),new B.q(i,h),g]),new B.d0([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
qPv(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ex(8,D.f9o,!1,y.S)
for(x=y.e,w=J.cv(d),v=0;v<6;++v){u=D.ZF[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.qRZ(A.pPs(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.d0([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
nPQ(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.ZF[x]===d?1:0)
return w},
p4Y(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cv(d),w=J.cv(e),v=0;v<x.gaf(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
aj5(d){var x,w,v
for(x=J.cv(d),w=0,v=1;v<x.gaf(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.ZF[w]},
f0f(d){var x,w,v,u=A.aj5(d).a
for(x=J.cv(d),w=0;w<x.gaf(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
uB(d,e,f,g,h){var x=null
return new A.mY(h,x,d,f,e?D.b9c:D.H5,x,x,x,0,g)},
ZI(d){var x,w,v,u=null
A:{if(d instanceof A.mY){x=d
break A}if(d instanceof B.ck){w=d.a
v=d.b
x=A.uB(v,!1,u,w,D.cq)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.uB(v,!1,u,w,D.oK)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.uB(v,!1,u,w,D.uG)
break A}if(d instanceof B.ma){w=d.a
x=A.uB(C.bu,!0,u,w,D.cq)
break A}x=u
break A}return x},
px5(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.p4Y(d.gamt(),e.gamt(),f)
if(d.gaEb()||e.gaEb()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.p4Y(d.aLt(v),e.aLt(v),f))
u=C.d.cz(w,new A.hIe())
t=B.fW(d.a,e.a,f)
s=A.aj5(x)
r=A.aj5(w[0])
q=A.aj5(w[1])
p=A.aj5(w[2])
o=A.aj5(w[3])
n=B.rT(d.d,e.d,f)
n.toString
m=A.pS0(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.br(l,e.e,f)
else l=f<0.5?l:e.e
k=A.f0f(x)
if(u)w=null
j=B.qm(d.x,e.x,f)
i=B.br(d.y,e.y,f)
i.toString
return new A.mY(s,new A.djf(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fW(d.a,e.a,f)
t=A.aj5(x)
s=B.rT(d.d,e.d,f)
s.toString
r=A.pS0(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.br(q,e.e,f)
else q=f<0.5?q:e.e
p=A.f0f(x)
o=B.qm(d.x,e.x,f)
n=B.br(d.y,e.y,f)
n.toString
return new A.mY(t,null,s,q,r,p,null,o,n,w)},
qos(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bv(d[x],e[x]))return!1
return!0},
Qe:function Qe(d,e){this.a=d
this.b=e},
nL_:function nL_(){},
nL0:function nL0(){},
nL1:function nL1(){},
nL2:function nL2(){},
nL3:function nL3(){},
djf:function djf(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hIn:function hIn(){},
mY:function mY(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
hIj:function hIj(){},
hIe:function hIe(){},
hIi:function hIi(){},
hIf:function hIf(d,e){this.a=d
this.b=e},
hIh:function hIh(d,e,f){this.a=d
this.b=e
this.c=f},
hIg:function hIg(d,e){this.a=d
this.b=e},
hId:function hId(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hIk:function hIk(){},
mG:function mG(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hIl:function hIl(d){this.a=d},
hIm:function hIm(){},
eji:function eji(){},
ejj:function ejj(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[320],A)
D=c[888]
E=c[597]
G=c[824]
H=c[350]
F=c[419]
A.Qe.prototype={
a8(){return"RawCornerStyle."+this.b}}
A.djf.prototype={
gaH7(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb3(d){return C.d.cz(this.gaH7(),new A.hIn())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.djf&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga9(d){var x=this
return B.aO(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
mK(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.aq(s,", ")+")"},
O(d){return this.mK()}}
A.mY.prototype={
gz7(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gamt(){var x=this.r
return x==null?A.nPQ(this.b):x},
gaEb(){if(this.w==null){var x=this.c
x=x==null?null:x.gb3(0)
x=x===!1}else x=!0
return x},
aLt(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaH7()[d]
if(w!=null)return A.nPQ(w)
return this.gamt()},
gajE(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cq){w=x.c
w=w==null?null:C.d.cz(w.gaH7(),new A.hIj())
w=w!==!1}return w},
aQx(d,e){var x=this,w=x.x
return new A.mY(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.D:w).G(0,d),Math.max(x.y,e),x.a)},
rI(d){return this.aQx(d,0)},
gfg(){var x=this.a.gi_()
return new B.K(x,x,x,x)},
W(d){var x,w=this,v=w.a.W(d),u=w.d.bm(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bm(0,d)
return new A.mY(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
ao1(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.H5
return new A.mY(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bn(d){var x=null
return this.ao1(x,x,x,d,x)},
jM(d){var x=null
return this.ao1(d,x,x,x,x)},
aNv(d,e){return this.ao1(d,e,null,null,null)},
kn(d,e){var x=A.ZI(d)
if(x!=null)return A.px5(x,this,e)
return this.v3(d,e)},
ky(d,e){var x=A.ZI(d)
if(x!=null)return A.px5(this,x,e)
return this.v4(d,e)},
bni(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a6(a4),a1=d.x,a2=a1==null?null:a1.a6(a4)
if(a2==null)a2=C.D
x=a3.aA(-a5)
w=new A.hIi()
v=new A.hIg(new A.hIf(d,w),new A.hIh(d,Math.max(x.gaF()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.B
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaEb()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aLt(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ex(4,d.gamt(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].uB(0,C.au)
o=g[1].uB(0,C.au)
f=g[2].uB(0,C.au)
e=B.qq(x,g[3].uB(0,C.au),f,a1,o).HB()
return new B.bE(x,B.a([new B.ap(e.e,e.f),new B.ap(e.r,e.w),new B.ap(e.x,e.y),new B.ap(e.z,e.Q)],y.K),m)},
a5i(d,e,f){var x=this.bni(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qq(x.a,w[3],t,v,u)},
cM1(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.q(a0,a1),new B.q(a2,a1),new B.q(a2,a3),new B.q(a0,a3)],y.g)
a3=$.C()
a0=B.a([],y.v)
x=new B.ad(a3.r,C.O,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.hId(a4,u,s,r)
p=q.$1(C.kj)
a3=p.a
t=p.b
if(u===0){a3=new B.bo(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bO(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.as(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bO(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.f0f(o)==null?A.aj5(o):d
if(n==null){o.toString
m=A.qPv(o,s,r)}else m=A.pPs(n,s,r)
l=n===D.uG||n===D.a3T||n===D.a3U
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.A)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.as(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bO(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.oo(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bO(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.L(new B.di())
return x},
Ed(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gajE()){x=new B.ad($.C().r,C.O,null,null,B.a([],y.v))
x.L(new B.ff(p.a5i(d,e,f)))
return x}x=$.q5g()
B.lV(p)
w=x.a.get(p)
if(w==null){w=B.at(y.z,y.i)
x.a_(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bE(new B.D(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gaf(w)>=8)w.bM(0)
q=p.bni(new B.w(0,0,0+v,0+t),e,f)
r=p.cM1(q.a,q.b,q.c)
w.a_(0,s,r)}return r.bN(new B.q(x,u))},
cQ(d,e){return this.Ed(d,e,0)},
iz(d){return this.cQ(d,null)},
hB(d,e){return this.Ed(d,e,this.a.gi_())},
mM(d){return this.hB(d,null)},
gqO(){return!0},
mZ(d,e,f,g){if(this.gajE())d.c_(this.a5i(e,g,0),f)
else d.aa(this.Ed(e,g,0),f)},
x0(d,e,f){return this.mZ(d,e,f,null)},
fX(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b9)return
x=t.b
if(x===0){if(u.gajE())d.c_(u.a5i(e,f,0),t.ln())
else d.aa(u.Ed(e,f,0),t.ln())
return}if(u.gajE()){x=u.a5i(e,f,-t.gxq())
w=u.a5i(e,f,t.gi_())
$.C()
v=B.G()
v.r=t.a.gt()
d.vi(x,w,v)
return}d.aa(u.Ed(e,f,-(x*t.d)/2),t.ln())},
K(d,e){return this.fX(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.mY&&e.a.j(0,x.a)&&e.b===x.b&&J.I(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bv(e.r,x.r)&&A.qos(e.w,x.w)&&J.I(e.x,x.x)&&e.y===x.y},
ga9(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.de(v)
x=w.w
if(x==null)x=null
else x=B.de(new B.rX(x,new A.hIk(),B.aP(x).m("rX<1,a8?>")))
return B.aO(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
O(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gz7())x="full"
else{w=u.d
x=t.length===0?w.O(0):w.O(0)+", full at "+C.d.aq(t,", ")}t=u.c
v=t==null||t.gb3(0)?"":" "+t.mK()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.O(0)+")"}}
A.mG.prototype={
h1(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
bwR(d,e){var x,w,v,u=this,t=null,s=d===E.bo
if(s||d===E.bq)x=C.bu
else{x=u.h1(d)
x=B.fK(new B.ap(x,x))}w=s?D.b9c:D.H5
v=s?u.r:t
return new A.mY(u.a,t,x,v,w,u.w,t,t,0,e)},
Ez(d){return this.bwR(d,C.q)},
aMo(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bq
x=d.b
if(x==null)x=E.bq
w=d.c
if(w==null)w=E.bq
v=d.d
if(v==null)v=E.bq
if(i===x&&x===w&&w===v)return k.bwR(i,e)
u=new A.hIl(k)
t=new A.hIm()
s=C.d.k(B.a([i,x,w,v],y.U),E.bo)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.mY(k.a,j,new H.j1(r,q,p,u),l,new B.d0([o,n,m,t]),k.w,j,j,0,e)},
qB(d){return this.aMo(d,C.q)},
ul(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.mG(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
MX(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.mG(v,u,t,s,r,q,x.r,w)},
by2(d){var x=null
return this.MX(x,d,x,x,x,x)},
aNo(d){var x=null
return this.MX(x,x,x,x,d,x)},
bya(d){var x=null
return this.MX(x,x,x,d,x,x)},
by7(d){var x=null
return this.MX(x,x,d,x,x,x)},
by1(d){var x=null
return this.MX(d,x,x,x,x,x)},
byh(d){var x=null
return this.MX(x,x,x,x,x,d)},
ao2(d,e,f,g,h){return this.MX(d,e,f,g,h,null)},
a8b(d,e,f,g){return this.MX(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.mG&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bv(e.w,w.w)
else x=!0
return x},
ga9(d){var x=this,w=x.w
if(w==null)w=null
else w=B.de(w)
return B.aO(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.eji.prototype={}
A.ejj.prototype={}
var z=a.updateTypes(["x(Qe?)","ap(n5)","p(n5)"])
A.nL_.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:227}
A.nL0.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:227}
A.nL1.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:227}
A.nL2.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:227}
A.nL3.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cE(e*d)/e},
$S:13}
A.hIn.prototype={
$1(d){return d==null},
$S:z+0}
A.hIj.prototype={
$1(d){return d==null||d===D.cq},
$S:z+0}
A.hIe.prototype={
$1(d){return A.f0f(d)==null},
$S:1891}
A.hIi.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cv(d),w=0,v=0;v<6;++v){u=D.ZF[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.qKY(u,e,f)}return w},
$S:612}
A.hIf.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:612}
A.hIh.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eW(this.c.$3(d,x,e)),0))},
$S:1893}
A.hIg.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ap(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.a6n(w,new B.ap(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1894}
A.hId.prototype={
$1(d){var x=this,w=x.b
return x.a[w].ar(0,D.eoy[w].bm(0,d.a*x.c)).ar(0,D.e8K[w].bm(0,d.b*x.d))},
$S:310}
A.hIk.prototype={
$1(d){return d},
$S:442}
A.hIl.prototype={
$1(d){var x
if(d===E.bq||d===E.bo)x=C.au
else{x=this.a.h1(d)
x=new B.ap(x,x)}return x},
$S:z+1}
A.hIm.prototype={
$1(d){return d===E.bo?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Qe,B.fU)
v(B.d6,[A.nL_,A.nL0,A.nL1,A.nL2,A.hIn,A.hIj,A.hIe,A.hIi,A.hIf,A.hIg,A.hId,A.hIk,A.hIl,A.hIm])
v(B.dQ,[A.nL3,A.hIh])
v(B.a8,[A.ejj,A.eji])
w(A.djf,A.ejj)
w(A.mY,B.dj)
w(A.mG,A.eji)
x(A.eji,B.bD)
x(A.ejj,B.bD)})()
B.cs(b.typeUniverse,JSON.parse('{"mY":{"dj":[],"fl":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("rj"),b:x("o<V<p>>"),g:x("o<q>"),v:x("o<eO>"),K:x("o<ap>"),U:x("o<n5>"),e:x("o<+(q,q,q,q)>"),s:x("o<m>"),n:x("o<p>"),m:x("o<Qe?>"),H:x("V<p>"),i:x("iF"),z:x("+(D,nn?,p)"),S:x("+(q,q,q,q)"),Q:x("qO")}})();(function constants(){var x=a.makeConstList
D.uG=new A.Qe(2,"bevel")
D.cq=new A.Qe(0,"round")
D.H5=new B.d0([0,0,0,0])
D.e8K=x([C.kj,C.ds,F.L1,F.r7],y.g)
D.oK=new A.Qe(1,"continuous")
D.a3T=new A.Qe(3,"notch")
D.a3U=new A.Qe(4,"step")
D.akh=new A.Qe(5,"concave")
D.ZF=x([D.cq,D.oK,D.uG,D.a3T,D.a3U,D.akh],B.M("o<Qe>"))
D.eIR=new B.q(0.72,0)
D.eJq=new B.q(0.44,0)
D.b1z=new B.q(0.22,0.22)
D.f9b=new B.d0([C.kj,D.eIR,D.eJq,D.b1z])
D.eHI=new B.q(0,0.44)
D.eI9=new B.q(0,0.72)
D.f9c=new B.d0([D.b1z,D.eHI,D.eI9,C.ds])
D.efA=x([D.f9b,D.f9c],y.e)
D.eoy=x([C.ds,F.L1,F.r7,C.kj],y.g)
D.wg=new A.mG(D.cq,4,8,12,16,28,null,null)
D.b9c=new B.d0([1,1,1,1])
D.f9o=new B.d0([C.F,C.F,C.F,C.F])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"rga","q5g",()=>B.q1("RawCornerBorder paths"))})()};
(a=>{a["sE0oTxHX9HJhOFZ1FYA4szZlRs0="]=a.current})($__dart_deferred_initializers__);