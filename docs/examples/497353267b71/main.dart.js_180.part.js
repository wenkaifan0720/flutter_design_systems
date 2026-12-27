((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
v9t(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.bh([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
wcf(d,e,f){var x
A:{if(D.d4===d||D.ro===d){x=e-f
break A}if(D.wj===d){x=e-0.5857864376269049*f
break A}if(D.acH===d||D.acI===d){x=e
break A}if(D.awa===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
ucD(d,e){var x,w=B.om(d,e,0.3333333333333333)
w.toString
x=B.om(d,e,0.6666666666666666)
x.toString
return new B.bh([d,w,x,e])},
v4t(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.bh([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
v6r(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.v4t(new A.rrF(),new A.rrG(),2)
case 5:return A.v4t(new A.rrH(),new A.rrI(),2)
case 1:return D.f0N
case 2:return B.a([A.ucD(C.kA,C.e4)],y.e)
case 3:return B.a([A.ucD(C.kA,G.E7),A.ucD(G.E7,C.e4)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.cn(x)))
v=new A.rrJ()
u=B.a([C.kA],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.q(v.$2(1-(t-1)/x,e),r))
u.push(new B.q(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.om(s,p,0.3333333333333333)
o.toString
n=B.om(s,p,0.6666666666666666)
n.toString
x.push(new B.bh([s,o,n,p]))}return x}},
wjL(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aD(d,y.S)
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
C.d.lq(f,w)
C.d.a3G(f,w,B.a([new B.bh([p,new B.q(r,l),new B.q(i,h),g]),new B.bh([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
wgY(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.f1(8,D.hbs,!1,y.S)
for(x=y.e,w=J.cF(d),v=0;v<6;++v){u=D.a6U[v]
t=w.v(d,u.a)
if(t===0)continue
s=A.wjL(A.v6r(u,e,f))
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
r.push(new B.bh([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
rxg(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.a6U[x]===d?1:0)
return w},
ucA(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cF(d),w=J.cF(e),v=0;v<x.gad(d);++v)u.push(x.v(d,v)+(w.v(e,v)-x.v(d,v))*f)
return u},
auH(d){var x,w,v
for(x=J.cF(d),w=0,v=1;v<x.gad(d);++v)if(x.v(d,v)>x.v(d,w))w=v
return D.a6U[w]},
hrD(d){var x,w,v,u=A.auH(d).a
for(x=J.cF(d),w=0;w<x.gad(d);++w){v=x.v(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
yu(d,e,f,g,h){var x=null
return new A.pd(h,x,d,f,e?D.brA:D.LN,x,x,x,0,g)},
a0I(d){var x,w,v,u=null
A:{if(d instanceof A.pd){x=d
break A}if(d instanceof B.cR){w=d.a
v=d.b
x=A.yu(v,!1,u,w,D.d4)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.yu(v,!1,u,w,D.ro)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.yu(v,!1,u,w,D.wj)
break A}if(d instanceof B.oc){w=d.a
x=A.yu(C.bF,!0,u,w,D.d4)
break A}x=u
break A}return x},
uMd(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.ucA(d.gavc(),e.gavc(),f)
if(d.gaOF()||e.gaOF()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.ucA(d.aX4(v),e.aX4(v),f))
u=C.d.cH(w,new A.jFD())
t=B.hX(d.a,e.a,f)
s=A.auH(x)
r=A.auH(w[0])
q=A.auH(w[1])
p=A.auH(w[2])
o=A.auH(w[3])
n=B.wh(d.d,e.d,f)
n.toString
m=A.v9t(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bL(l,e.e,f)
else l=f<0.5?l:e.e
k=A.hrD(x)
if(u)w=null
j=B.ud(d.x,e.x,f)
i=B.bL(d.y,e.y,f)
i.toString
return new A.pd(s,new A.ekx(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.hX(d.a,e.a,f)
t=A.auH(x)
s=B.wh(d.d,e.d,f)
s.toString
r=A.v9t(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bL(q,e.e,f)
else q=f<0.5?q:e.e
p=A.hrD(x)
o=B.ud(d.x,e.x,f)
n=B.bL(d.y,e.y,f)
n.toString
return new A.pd(t,null,s,q,r,p,null,o,n,w)},
vMh(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.by(d[x],e[x]))return!1
return!0},
TE:function TE(d,e){this.a=d
this.b=e},
rrF:function rrF(){},
rrG:function rrG(){},
rrH:function rrH(){},
rrI:function rrI(){},
rrJ:function rrJ(){},
ekx:function ekx(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
jFM:function jFM(){},
pd:function pd(d,e,f,g,h,i,j,k,l,m){var _=this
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
jFI:function jFI(){},
jFD:function jFD(){},
jFH:function jFH(){},
jFE:function jFE(d,e){this.a=d
this.b=e},
jFG:function jFG(d,e,f){this.a=d
this.b=e
this.c=f},
jFF:function jFF(d,e){this.a=d
this.b=e},
jFC:function jFC(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
jFJ:function jFJ(){},
oo:function oo(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
jFK:function jFK(d){this.a=d},
jFL:function jFL(){},
fAL:function fAL(){},
fAM:function fAM(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[334],A)
D=c[1059]
E=c[757]
G=c[993]
H=c[385]
F=c[482]
A.TE.prototype={
ab(){return"RawCornerStyle."+this.b}}
A.ekx.prototype={
gaRS(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.d.cH(this.gaRS(),new A.jFM())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ekx&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
gaa(d){var x=this
return B.aY(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
oc(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.ao(s,", ")+")"},
W(d){return this.oc()}}
A.pd.prototype={
gC2(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gavc(){var x=this.r
return x==null?A.rxg(this.b):x},
gaOF(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
aX4(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaRS()[d]
if(w!=null)return A.rxg(w)
return this.gavc()},
garO(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.d4){w=x.c
w=w==null?null:C.d.cH(w.gaRS(),new A.jFI())
w=w!==!1}return w},
b23(d,e){var x=this,w=x.x
return new A.pd(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.B:w).G(0,d),Math.max(x.y,e),x.a)},
uZ(d){return this.b23(d,0)},
gfL(){var x=this.a.gj4()
return new B.I(x,x,x,x)},
N(d){var x,w=this,v=w.a.N(d),u=w.d.ba(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.ba(0,d)
return new A.pd(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
ax_(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.LN
return new A.pd(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bA(d){var x=null
return this.ax_(x,x,x,d,x)},
kY(d){var x=null
return this.ax_(d,x,x,x,x)},
aZR(d,e){return this.ax_(d,e,null,null,null)},
lp(d,e){var x=A.a0I(d)
if(x!=null)return A.uMd(x,this,e)
return this.wU(d,e)},
lx(d,e){var x=A.a0I(d)
if(x!=null)return A.uMd(this,x,e)
return this.wV(d,e)},
bF0(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a5(a4),a1=d.x,a2=a1==null?null:a1.a5(a4)
if(a2==null)a2=C.B
x=a3.ap(-a5)
w=new A.jFH()
v=new A.jFF(new A.jFE(d,w),new A.jFG(d,Math.max(x.gaG()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.E
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaOF()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aX4(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.f1(4,d.gavc(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].x8(0,C.aD)
o=g[1].x8(0,C.aD)
f=g[2].x8(0,C.aD)
e=B.t7(x,g[3].x8(0,C.aD),f,a1,o).GK()
return new B.bn(x,B.a([new B.aq(e.e,e.f),new B.aq(e.r,e.w),new B.aq(e.x,e.y),new B.aq(e.z,e.Q)],y.K),m)},
aba(d,e,f){var x=this.bF0(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.t7(x.a,w[3],t,v,u)},
djP(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.q(a0,a1),new B.q(a2,a1),new B.q(a2,a3),new B.q(a0,a3)],y.g)
a3=$.B()
a0=B.a([],y.v)
x=new B.ac(a3.r,C.P,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.jFC(a4,u,s,r)
p=q.$1(C.kA)
a3=p.a
t=p.b
if(u===0){a3=new B.bb(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bL(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.ag(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bL(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.hrD(o)==null?A.auH(o):d
if(n==null){o.toString
m=A.wgY(o,s,r)}else m=A.v6r(n,s,r)
l=n===D.wj||n===D.acH||n===D.acI
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.D)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.ag(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bL(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.nS(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bL(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.M(new B.dv())
return x},
E3(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.garO()){x=new B.ac($.B().r,C.P,null,null,B.a([],y.v))
x.M(new B.f5(p.aba(d,e,f)))
return x}x=$.vrx()
B.ml(p)
w=x.a.get(p)
if(w==null){w=B.ax(y.z,y.i)
x.a2(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bn(new B.F(v,t),e,f)
r=w.v(0,s)
if(r==null){if(w.gad(w)>=8)w.bT(0)
q=p.bF0(new B.x(0,0,0+v,0+t),e,f)
r=p.djP(q.a,q.b,q.c)
w.a2(0,s,r)}return r.bO(new B.q(x,u))},
d6(d,e){return this.E3(d,e,0)},
jn(d){return this.d6(d,null)},
iu(d,e){return this.E3(d,e,this.a.gj4())},
o2(d){return this.iu(d,null)},
gu1(){return!0},
ow(d,e,f,g){if(this.garO())d.bV(this.aba(e,g,0),f)
else d.a9(this.E3(e,g,0),f)},
zL(d,e,f){return this.ow(d,e,f,null)},
hr(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.bo)return
x=t.b
if(x===0){if(u.garO())d.bV(u.aba(e,f,0),t.mO())
else d.a9(u.E3(e,f,0),t.mO())
return}if(u.garO()){x=u.aba(e,f,-t.gA9())
w=u.aba(e,f,t.gj4())
$.B()
v=B.E()
v.r=t.a.gq()
d.xR(x,w,v)
return}d.a9(u.E3(e,f,-(x*t.d)/2),t.mO())},
I(d,e){return this.hr(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.pd&&e.a.j(0,x.a)&&e.b===x.b&&J.K(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.by(e.r,x.r)&&A.vMh(e.w,x.w)&&J.K(e.x,x.x)&&e.y===x.y},
gaa(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dx(v)
x=w.w
if(x==null)x=null
else x=B.dx(new B.rx(x,new A.jFJ(),B.aN(x).n("rx<1,af?>")))
return B.aY(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
W(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gC2())x="full"
else{w=u.d
x=t.length===0?w.W(0):w.W(0)+", full at "+C.d.ao(t,", ")}t=u.c
v=t==null||t.gb2(0)?"":" "+t.oc()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.W(0)+")"}}
A.oo.prototype={
h8(d){var x,w=this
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
bQO(d,e){var x,w,v,u=this,t=null,s=d===E.bH
if(s||d===E.bS)x=C.bF
else{x=u.h8(d)
x=B.hm(new B.aq(x,x))}w=s?D.brA:D.LN
v=s?u.r:t
return new A.pd(u.a,t,x,v,w,u.w,t,t,0,e)},
yz(d){return this.bQO(d,C.t)},
aYA(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bS
x=d.b
if(x==null)x=E.bS
w=d.c
if(w==null)w=E.bS
v=d.d
if(v==null)v=E.bS
if(i===x&&x===w&&w===v)return k.bQO(i,e)
u=new A.jFK(k)
t=new A.jFL()
s=C.d.k(B.a([i,x,w,v],y.U),E.bH)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.pd(k.a,j,new H.kr(r,q,p,u),l,new B.bh([o,n,m,t]),k.w,j,j,0,e)},
tO(d){return this.aYA(d,C.t)},
vL(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.oo(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
R_(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.oo(v,u,t,s,r,q,x.r,w)},
bS0(d){var x=null
return this.R_(x,d,x,x,x,x)},
aZM(d){var x=null
return this.R_(x,x,x,x,d,x)},
bS8(d){var x=null
return this.R_(x,x,x,d,x,x)},
bS5(d){var x=null
return this.R_(x,x,d,x,x,x)},
bS_(d){var x=null
return this.R_(d,x,x,x,x,x)},
bSe(d){var x=null
return this.R_(x,x,x,x,x,d)},
ax1(d,e,f,g,h){return this.R_(d,e,f,g,h,null)},
aeq(d,e,f,g){return this.R_(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.oo&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.by(e.w,w.w)
else x=!0
return x},
gaa(d){var x=this,w=x.w
if(w==null)w=null
else w=B.dx(w)
return B.aY(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.fAL.prototype={}
A.fAM.prototype={}
var z=a.updateTypes(["y(TE?)","aq(pc)","n(pc)"])
A.rrF.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:176}
A.rrG.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:176}
A.rrH.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:176}
A.rrI.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:176}
A.rrJ.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cU(e*d)/e},
$S:14}
A.jFM.prototype={
$1(d){return d==null},
$S:z+0}
A.jFI.prototype={
$1(d){return d==null||d===D.d4},
$S:z+0}
A.jFD.prototype={
$1(d){return A.hrD(d)==null},
$S:2067}
A.jFH.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cF(d),w=0,v=0;v<6;++v){u=D.a6U[v]
t=x.v(d,u.a)
if(t!==0)w+=t*A.wcf(u,e,f)}return w},
$S:846}
A.jFE.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:846}
A.jFG.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.fp(this.c.$3(d,x,e)),0))},
$S:2069}
A.jFF.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aq(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.D(g,0,1)
if(g===0)return w
x=this.b
x=B.afK(w,new B.aq(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:2070}
A.jFC.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aA(0,D.fb9[w].ba(0,d.a*x.c)).aA(0,D.eTG[w].ba(0,d.b*x.d))},
$S:370}
A.jFJ.prototype={
$1(d){return d},
$S:540}
A.jFK.prototype={
$1(d){var x
if(d===E.bS||d===E.bH)x=C.aD
else{x=this.a.h8(d)
x=new B.aq(x,x)}return x},
$S:z+1}
A.jFL.prototype={
$1(d){return d===E.bH?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.TE,B.hy)
v(B.dn,[A.rrF,A.rrG,A.rrH,A.rrI,A.jFM,A.jFI,A.jFD,A.jFH,A.jFE,A.jFF,A.jFC,A.jFJ,A.jFK,A.jFL])
v(B.e9,[A.rrJ,A.jFG])
v(B.af,[A.fAM,A.fAL])
w(A.ekx,A.fAM)
w(A.pd,B.dH)
w(A.oo,A.fAL)
x(A.fAL,B.bQ)
x(A.fAM,B.bQ)})()
B.cB(b.typeUniverse,JSON.parse('{"TE":{"aw":[]},"pd":{"dH":[],"hf":[]}}'))
var y=(function rtii(){var x=B.Q
return{_:x("vI"),b:x("o<W<n>>"),g:x("o<q>"),v:x("o<f7>"),K:x("o<aq>"),U:x("o<pc>"),e:x("o<+(q,q,q,q)>"),s:x("o<j>"),n:x("o<n>"),m:x("o<TE?>"),H:x("W<n>"),i:x("j8"),z:x("+(F,oL?,n)"),S:x("+(q,q,q,q)"),Q:x("uT")}})();(function constants(){var x=a.makeConstList
D.wj=new A.TE(2,"bevel")
D.d4=new A.TE(0,"round")
D.LN=new B.bh([0,0,0,0])
D.eTG=x([C.kA,C.e4,F.Qm,F.rj],y.g)
D.ro=new A.TE(1,"continuous")
D.acH=new A.TE(3,"notch")
D.acI=new A.TE(4,"step")
D.awa=new A.TE(5,"concave")
D.a6U=x([D.d4,D.ro,D.wj,D.acH,D.acI,D.awa],B.Q("o<TE>"))
D.fAg=new B.q(0.72,0)
D.fB2=new B.q(0.44,0)
D.biN=new B.q(0.22,0.22)
D.hbb=new B.bh([C.kA,D.fAg,D.fB2,D.biN])
D.fyy=new B.q(0,0.44)
D.fz5=new B.q(0,0.72)
D.hbc=new B.bh([D.biN,D.fyy,D.fz5,C.e4])
D.f0N=x([D.hbb,D.hbc],y.e)
D.fb9=x([C.e4,F.Qm,F.rj,C.kA],y.g)
D.xS=new A.oo(D.d4,4,8,12,16,28,null,null)
D.brA=new B.bh([1,1,1,1])
D.hbs=new B.bh([C.L,C.L,C.L,C.L])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"wNs","vrx",()=>B.pU("RawCornerBorder paths"))})()};
(a=>{a["YvCg/DS1cRIU3bAEOmU/d2KvRdw="]=a.current})($__dart_deferred_initializers__);