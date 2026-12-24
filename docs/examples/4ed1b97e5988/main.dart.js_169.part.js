((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
pyx(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.d1([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
qq5(d,e,f){var x
A:{if(D.cn===d||D.os===d){x=e-f
break A}if(D.tY===d){x=e-0.5857864376269049*f
break A}if(D.a3_===d||D.a30===d){x=e
break A}if(D.aiW===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
oNQ(d,e){var x,w=B.mO(d,e,0.3333333333333333)
w.toString
x=B.mO(d,e,0.6666666666666666)
x.toString
return new B.d1([d,w,x,e])},
puE(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.d1([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
pw1(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.puE(new A.nub(),new A.nuc(),2)
case 5:return A.puE(new A.nud(),new A.nue(),2)
case 1:return D.ebq
case 2:return B.a([A.oNQ(C.k5,C.dg)],y.e)
case 3:return B.a([A.oNQ(C.k5,G.zj),A.oNQ(G.zj,C.dg)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cG(x)))
v=new A.nuf()
u=B.a([C.k5],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.q(v.$2(1-(t-1)/x,e),r))
u.push(new B.q(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mO(s,p,0.3333333333333333)
o.toString
n=B.mO(s,p,0.6666666666666666)
n.toString
x.push(new B.d1([s,o,n,p]))}return x}},
qwX(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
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
C.d.kN(f,w)
C.d.a7_(f,w,B.a([new B.d1([p,new B.q(r,l),new B.q(i,h),g]),new B.d1([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
quy(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eK(8,D.f4o,!1,y.S)
for(x=y.e,w=J.cE(d),v=0;v<6;++v){u=D.YN[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.qwX(A.pw1(u,e,f))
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
r.push(new B.d1([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
nz1(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.YN[x]===d?1:0)
return w},
oNP(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cE(d),w=J.cE(e),v=0;v<x.gaf(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
aho(d){var x,w,v
for(x=J.cE(d),w=0,v=1;v<x.gaf(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.YN[w]},
eUA(d){var x,w,v,u=A.aho(d).a
for(x=J.cE(d),w=0;w<x.gaf(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
ub(d,e,f,g,h){var x=null
return new A.n2(h,x,d,f,e?D.b75:D.G8,x,x,x,0,g)},
YG(d){var x,w,v,u=null
A:{if(d instanceof A.n2){x=d
break A}if(d instanceof B.ck){w=d.a
v=d.b
x=A.ub(v,!1,u,w,D.cn)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.ub(v,!1,u,w,D.os)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.ub(v,!1,u,w,D.tY)
break A}if(d instanceof B.lS){w=d.a
x=A.ub(C.bx,!0,u,w,D.cn)
break A}x=u
break A}return x},
pec(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.oNP(d.gajd(),e.gajd(),f)
if(d.gaAo()||e.gaAo()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.oNP(d.aHj(v),e.aHj(v),f))
u=C.d.cH(w,new A.hzJ())
t=B.fO(d.a,e.a,f)
s=A.aho(x)
r=A.aho(w[0])
q=A.aho(w[1])
p=A.aho(w[2])
o=A.aho(w[3])
n=B.rq(d.d,e.d,f)
n.toString
m=A.pyx(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bt(l,e.e,f)
else l=f<0.5?l:e.e
k=A.eUA(x)
if(u)w=null
j=B.q3(d.x,e.x,f)
i=B.bt(d.y,e.y,f)
i.toString
return new A.n2(s,new A.de0(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fO(d.a,e.a,f)
t=A.aho(x)
s=B.rq(d.d,e.d,f)
s.toString
r=A.pyx(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bt(q,e.e,f)
else q=f<0.5?q:e.e
p=A.eUA(x)
o=B.q3(d.x,e.x,f)
n=B.bt(d.y,e.y,f)
n.toString
return new A.n2(t,null,s,q,r,p,null,o,n,w)},
q42(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bx(d[x],e[x]))return!1
return!0},
Pb:function Pb(d,e){this.a=d
this.b=e},
nub:function nub(){},
nuc:function nuc(){},
nud:function nud(){},
nue:function nue(){},
nuf:function nuf(){},
de0:function de0(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hzS:function hzS(){},
n2:function n2(d,e,f,g,h,i,j,k,l,m){var _=this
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
hzO:function hzO(){},
hzJ:function hzJ(){},
hzN:function hzN(){},
hzK:function hzK(d,e){this.a=d
this.b=e},
hzM:function hzM(d,e,f){this.a=d
this.b=e
this.c=f},
hzL:function hzL(d,e){this.a=d
this.b=e},
hzI:function hzI(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hzP:function hzP(){},
mr:function mr(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hzQ:function hzQ(d){this.a=d},
hzR:function hzR(){},
edK:function edK(){},
edL:function edL(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[309],A)
D=c[858]
E=c[583]
G=c[809]
H=c[341]
F=c[405]
A.Pb.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.de0.prototype={
gaDd(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.d.cH(this.gaDd(),new A.hzS())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.de0&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aM(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
mp(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.an(s,", ")+")"},
N(d){return this.mp()}}
A.n2.prototype={
gAO(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gajd(){var x=this.r
return x==null?A.nz1(this.b):x},
gaAo(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
aHj(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaDd()[d]
if(w!=null)return A.nz1(w)
return this.gajd()},
gagw(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cn){w=x.c
w=w==null?null:C.d.cH(w.gaDd(),new A.hzO())
w=w!==!1}return w},
aMl(d,e){var x=this,w=x.x
return new A.n2(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.J:w).G(0,d),Math.max(x.y,e),x.a)},
ri(d){return this.aMl(d,0)},
gf1(){var x=this.a.ghS()
return new B.L(x,x,x,x)},
W(d){var x,w=this,v=w.a.W(d),u=w.d.bj(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bj(0,d)
return new A.n2(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
akH(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.G8
return new A.n2(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bg(d){var x=null
return this.akH(x,x,x,d,x)},
jJ(d){var x=null
return this.akH(d,x,x,x,x)},
aJl(d,e){return this.akH(d,e,null,null,null)},
kg(d,e){var x=A.YG(d)
if(x!=null)return A.pec(x,this,e)
return this.uD(d,e)},
kq(d,e){var x=A.YG(d)
if(x!=null)return A.pec(this,x,e)
return this.uE(d,e)},
bhE(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a5(a4),a1=d.x,a2=a1==null?null:a1.a5(a4)
if(a2==null)a2=C.J
x=a3.az(-a5)
w=new A.hzN()
v=new A.hzL(new A.hzK(d,w),new A.hzM(d,Math.max(x.gaD()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.B
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaAo()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aHj(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eK(4,d.gajd(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].ud(0,C.au)
o=g[1].ud(0,C.au)
f=g[2].ud(0,C.au)
e=B.q7(x,g[3].ud(0,C.au),f,a1,o).Go()
return new B.bC(x,B.a([new B.ao(e.e,e.f),new B.ao(e.r,e.w),new B.ao(e.x,e.y),new B.ao(e.z,e.Q)],y.K),m)},
a2K(d,e,f){var x=this.bhE(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.q7(x.a,w[3],t,v,u)},
cD5(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.q(a0,a1),new B.q(a2,a1),new B.q(a2,a3),new B.q(a0,a3)],y.g)
a3=$.C()
a0=B.a([],y.v)
x=new B.ad(a3.r,C.O,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.hzI(a4,u,s,r)
p=q.$1(C.k5)
a3=p.a
t=p.b
if(u===0){a3=new B.bo(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bL(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.ar(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bL(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.eUA(o)==null?A.aho(o):d
if(n==null){o.toString
m=A.quy(o,s,r)}else m=A.pw1(n,s,r)
l=n===D.tY||n===D.a3_||n===D.a30
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.A)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.ar(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bL(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.oE(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bL(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.J(new B.de())
return x},
D1(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gagw()){x=new B.ad($.C().r,C.O,null,null,B.a([],y.v))
x.J(new B.fe(p.a2K(d,e,f)))
return x}x=$.pMd()
B.mi(p)
w=x.a.get(p)
if(w==null){w=B.av(y.z,y.i)
x.a_(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bC(new B.D(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gaf(w)>=8)w.bV(0)
q=p.bhE(new B.x(0,0,0+v,0+t),e,f)
r=p.cD5(q.a,q.b,q.c)
w.a_(0,s,r)}return r.bN(new B.q(x,u))},
cP(d,e){return this.D1(d,e,0)},
ix(d){return this.cP(d,null)},
hv(d,e){return this.D1(d,e,this.a.ghS())},
mt(d){return this.hv(d,null)},
gqw(){return!0},
mH(d,e,f,g){if(this.gagw())d.bY(this.a2K(e,g,0),f)
else d.ab(this.D1(e,g,0),f)},
wm(d,e,f){return this.mH(d,e,f,null)},
fP(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b7)return
x=t.b
if(x===0){if(u.gagw())d.bY(u.a2K(e,f,0),t.lj())
else d.ab(u.D1(e,f,0),t.lj())
return}if(u.gagw()){x=u.a2K(e,f,-t.gwF())
w=u.a2K(e,f,t.ghS())
$.C()
v=B.G()
v.r=t.a.gt()
d.vB(x,w,v)
return}d.ab(u.D1(e,f,-(x*t.d)/2),t.lj())},
K(d,e){return this.fP(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.n2&&e.a.j(0,x.a)&&e.b===x.b&&J.I(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bx(e.r,x.r)&&A.q42(e.w,x.w)&&J.I(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dc(v)
x=w.w
if(x==null)x=null
else x=B.dc(new B.rv(x,new A.hzP(),B.aO(x).m("rv<1,a8?>")))
return B.aM(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gAO())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.an(t,", ")}t=u.c
v=t==null||t.gb2(0)?"":" "+t.mp()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.mr.prototype={
he(d){var x,w=this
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
bqQ(d,e){var x,w,v,u=this,t=null,s=d===E.bo
if(s||d===E.bd)x=C.bx
else{x=u.he(d)
x=B.fF(new B.ao(x,x))}w=s?D.b75:D.G8
v=s?u.r:t
return new A.n2(u.a,t,x,v,w,u.w,t,t,0,e)},
Fd(d){return this.bqQ(d,C.q)},
aIe(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bd
x=d.b
if(x==null)x=E.bd
w=d.c
if(w==null)w=E.bd
v=d.d
if(v==null)v=E.bd
if(i===x&&x===w&&w===v)return k.bqQ(i,e)
u=new A.hzQ(k)
t=new A.hzR()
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
return new A.n2(k.a,j,new H.iP(r,q,p,u),l,new B.d1([o,n,m,t]),k.w,j,j,0,e)},
qf(d){return this.aIe(d,C.q)},
tW(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.mr(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
Lr(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.mr(v,u,t,s,r,q,x.r,w)},
bs1(d){var x=null
return this.Lr(x,d,x,x,x,x)},
bsc(d){var x=null
return this.Lr(x,x,x,x,d,x)},
bs7(d){var x=null
return this.Lr(x,x,x,d,x,x)},
bs5(d){var x=null
return this.Lr(x,x,d,x,x,x)},
bs0(d){var x=null
return this.Lr(d,x,x,x,x,x)},
bse(d){var x=null
return this.Lr(x,x,x,x,x,d)},
akI(d,e,f,g,h){return this.Lr(d,e,f,g,h,null)},
a5y(d,e,f,g){return this.Lr(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.mr&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bx(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.dc(w)
return B.aM(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.edK.prototype={}
A.edL.prototype={}
var z=a.updateTypes(["z(Pb?)","ao(mP)","p(mP)"])
A.nub.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:222}
A.nuc.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:222}
A.nud.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:222}
A.nue.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:222}
A.nuf.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cu(e*d)/e},
$S:14}
A.hzS.prototype={
$1(d){return d==null},
$S:z+0}
A.hzO.prototype={
$1(d){return d==null||d===D.cn},
$S:z+0}
A.hzJ.prototype={
$1(d){return A.eUA(d)==null},
$S:1832}
A.hzN.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cE(d),w=0,v=0;v<6;++v){u=D.YN[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.qq5(u,e,f)}return w},
$S:681}
A.hzK.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:681}
A.hzM.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eT(this.c.$3(d,x,e)),0))},
$S:1834}
A.hzL.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ao(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.a4Z(w,new B.ao(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1835}
A.hzI.prototype={
$1(d){var x=this,w=x.b
return x.a[w].av(0,D.ekg[w].bj(0,d.a*x.c)).av(0,D.e4F[w].bj(0,d.b*x.d))},
$S:306}
A.hzP.prototype={
$1(d){return d},
$S:490}
A.hzQ.prototype={
$1(d){var x
if(d===E.bd||d===E.bo)x=C.au
else{x=this.a.he(d)
x=new B.ao(x,x)}return x},
$S:z+1}
A.hzR.prototype={
$1(d){return d===E.bo?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Pb,B.fW)
v(B.d6,[A.nub,A.nuc,A.nud,A.nue,A.hzS,A.hzO,A.hzJ,A.hzN,A.hzK,A.hzL,A.hzI,A.hzP,A.hzQ,A.hzR])
v(B.dU,[A.nuf,A.hzM])
v(B.a8,[A.edL,A.edK])
w(A.de0,A.edL)
w(A.n2,B.df)
w(A.mr,A.edK)
x(A.edK,B.bD)
x(A.edL,B.bD)})()
B.cv(b.typeUniverse,JSON.parse('{"n2":{"df":[],"f3":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("qW"),b:x("o<V<p>>"),g:x("o<q>"),v:x("o<eJ>"),K:x("o<ao>"),U:x("o<mP>"),e:x("o<+(q,q,q,q)>"),s:x("o<m>"),n:x("o<p>"),m:x("o<Pb?>"),H:x("V<p>"),i:x("it"),z:x("+(D,nw?,p)"),S:x("+(q,q,q,q)"),Q:x("qP")}})();(function constants(){var x=a.makeConstList
D.tY=new A.Pb(2,"bevel")
D.cn=new A.Pb(0,"round")
D.G8=new B.d1([0,0,0,0])
D.e4F=x([C.k5,C.dg,F.Kh,F.oq],y.g)
D.os=new A.Pb(1,"continuous")
D.a3_=new A.Pb(3,"notch")
D.a30=new A.Pb(4,"step")
D.aiW=new A.Pb(5,"concave")
D.YN=x([D.cn,D.os,D.tY,D.a3_,D.a30,D.aiW],B.M("o<Pb>"))
D.eEt=new B.q(0.72,0)
D.eF1=new B.q(0.44,0)
D.b_G=new B.q(0.22,0.22)
D.f4c=new B.d1([C.k5,D.eEt,D.eF1,D.b_G])
D.eDm=new B.q(0,0.44)
D.eDM=new B.q(0,0.72)
D.f4e=new B.d1([D.b_G,D.eDm,D.eDM,C.dg])
D.ebq=x([D.f4c,D.f4e],y.e)
D.ekg=x([C.dg,F.Kh,F.oq,C.k5],y.g)
D.vB=new A.mr(D.cn,4,8,12,16,28,null,null)
D.b75=new B.d1([1,1,1,1])
D.f4o=new B.d1([C.G,C.G,C.G,C.G])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"qV5","pMd",()=>B.qi("RawCornerBorder paths"))})()};
(a=>{a["DiPRMtZTrz5tlju+YS0pE7Yy8b8="]=a.current})($__dart_deferred_initializers__);