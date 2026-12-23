FROM eclipse-temurin:8-jre
COPY jarstaging/com/satish/demo-workshop/2.1.2/demo-workshop-2.1.2.jar /app/sample_app.jar
USER 10001
EXPOSE 8000
ENTRYPOINT ["java", "-jar", "/app/sample_app.jar"]
