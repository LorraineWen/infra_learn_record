#include<cuda_runtime.h>
#include<stdio.h>
__global__ void print_array(int *d_a,int* d_res,int size){
  for(int i=0;i<size;++i){
    d_res[0] += d_a[i];
    printf("d_a:%d\n",d_a[i]);
  }
}
int main(){
  int size=4*sizeof(int);
  int *h_a=(int*)malloc(size);
  int *h_b=(int*)malloc(size);
  int *d_a;
  for(int i=0;i<4;i++){
    h_a[i]=i;
  }
  cudaMalloc((void**)&d_a,size);
  cudaMemcpy(d_a,h_a,size,cudaMemcpyHostToDevice);
  int *res=(int*)malloc(4);
  res[0] = 0;
  int *d_res;
  cudaMalloc((void**)&d_res,4);
  //这里传入的参数分配的空间必须是显存，不然核函数访问内存就会直接奔溃
  print_array<<<1,1>>>(d_a,d_res,4);
  cudaDeviceSynchronize();
  //核函数计算的结果只能通过参数传出，传出后要从显存拷贝到内存中才能使用，不然会段错误
  cudaMemcpy(res,d_res,4,cudaMemcpyDeviceToHost);
  printf("res:%d\n",res[0]);
  free(h_a);
  free(h_b);
  free(res);
  cudaFree(d_a);
  cudaFree(d_res);
  return 0;
}