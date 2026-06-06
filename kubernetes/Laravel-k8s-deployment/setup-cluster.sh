if kind get clusters | grep -q "laravel-cluster"; then
    echo -e "${GREEN}Cluster already exists${NC}"
    exit 0
fi

kind create cluster --name=laravel-cluster --config=kind-config.yaml